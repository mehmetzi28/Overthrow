/*
    Description:
    Lets a rescued prisoner follow a player: on foot, and into and out of vehicles. The AI often
    loses its way or doesn't find a seat, so it gets some help after a while. Runs every 2 seconds
    on the server, where the prisoners are local.

    Parameters:
        _unit: OBJECT - The prisoner
        _escort: OBJECT - The player

    Usage: [_unit, _escort] call OT_fnc_operationFollow;

    Returns: Nothing
*/

params ["_unit", "_escort"];

if (_unit getVariable ["ACE_isUnconscious", false]) exitWith {};
private _inside = objectParent _unit;
private _vehicle = objectParent _escort;

// Nobody to follow, wait here
if (!alive _escort) exitWith {
    if (isNull _inside && { !isNil { _unit getVariable "OT_orderPos" } }) then {
        doStop _unit;
        _unit setVariable ["OT_orderPos", nil];
    };
};

if (!isNull _inside) exitWith {
    _unit setVariable ["OT_boardingSince", nil];
    // Get out with the player, unless another one is still inside
    if (_inside isNotEqualTo _vehicle && { abs speed _inside < 5 } && { ((getPos _inside) select 2) < 3 } && { (crew _inside) findIf { isPlayer _x && { alive _x } } isEqualTo -1 }) then {
        unassignVehicle _unit;
        moveOut _unit;
        _unit setVariable ["OT_orderPos", nil];
        _unit setVariable ["OT_lastPos", nil];
    };
};

private _distance = _unit distance _escort;

if (!isNull _vehicle) exitWith {
    // Don't run after a vehicle that drives off
    if (_distance > 40 || { abs speed _vehicle > 8 } || { ((getPos _vehicle) select 2) > 3 }) exitWith {
        _unit setVariable ["OT_boardingSince", nil];
    };
    private _cargo = _vehicle emptyPositions "cargo";
    private _turrets = ((fullCrew [_vehicle, "turret", true]) select { isNull (_x select 0) && { _x select 4 } }) apply { _x select 3 };
    if (_cargo isEqualTo 0 && { _turrets isEqualTo [] }) exitWith {
        if (time > (_escort getVariable ["OT_noSeatsWarning", 0])) then {
            _escort setVariable ["OT_noSeatsWarning", time + 30];
            "There are not enough seats for the prisoners" remoteExec ["OT_fnc_notifyMinor", _escort, false];
        };
    };

    private _since = _unit getVariable "OT_boardingSince";
    if (isNil "_since") exitWith {
        _unit setVariable ["OT_boardingSince", time];
        _unit setVariable ["OT_orderPos", nil];
        if (_cargo > 0) then {
            _unit assignAsCargo _vehicle;
            [_unit] orderGetIn true;
        } else {
            _unit doMove (getPosATL _vehicle);
        };
    };
    if ((time - _since) > 12) then {
        if (_cargo > 0) then {
            _unit moveInCargo _vehicle;
        } else {
            _unit moveInTurret [_vehicle, _turrets select 0];
        };
    };
};

// On foot
if (!isNil { _unit getVariable "OT_boardingSince" }) then {
    _unit setVariable ["OT_boardingSince", nil];
    [_unit] orderGetIn false;
    unassignVehicle _unit;
};

private _lastPos = _unit getVariable ["OT_lastPos", [0, 0, 0]];
if ((_unit distance2D _lastPos) > 3 || { _distance < 25 }) then {
    _unit setVariable ["OT_lastPos", getPosATL _unit];
    _unit setVariable ["OT_lastMove", time];
};

// Stuck or left far behind. Only without NATO around, or it could be used to skip the fight
if (
    (_distance > 300 || { time - (_unit getVariable ["OT_lastMove", time]) > 25 })
        && { (_unit nearEntities ["CAManBase", 100]) findIf { alive _x && { (side group _x) isEqualTo blufor } } isEqualTo -1 }
) exitWith {
    private _place = (_escort getPos [15, (getDir _escort) + 180]) findEmptyPosition [0, 15, typeOf _unit];
    if (_place isNotEqualTo [] && { !surfaceIsWater _place }) then {
        _unit setPosATL _place;
        _unit setVariable ["OT_orderPos", nil];
        _unit setVariable ["OT_lastMove", time];
    };
};

if (_distance < 6) exitWith {};
private _target = getPosATL _escort;
if ((_target distance2D (_unit getVariable ["OT_orderPos", [0, 0, 0]])) > 5) then {
    _unit doMove _target;
    _unit setVariable ["OT_orderPos", _target];
};
