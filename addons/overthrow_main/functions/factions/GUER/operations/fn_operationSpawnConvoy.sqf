/*
    Description:
    Puts the convoy on the road and sends it off.

    Parameters:
        _op: HASHMAP - Operation

    Usage: [_op] spawn OT_fnc_operationSpawnConvoy;

    Returns: Nothing
*/

params ["_op"];

private _route = _op get "route";
private _objects = _op get "objects";

// Armed vehicles at the front and, if there are two, at the back
private _classes = [[selectRandom OT_NATO_Vehicles_GroundSupport, false]];
for "_i" from 1 to (_op get "trucks") do {
    _classes pushBack [selectRandom OT_NATO_Vehicle_Transport, true];
};
if ((_op get "escorts") > 1) then { _classes pushBack [selectRandom OT_NATO_Vehicles_GroundSupport, false] };

private _group = createGroup [blufor, false];
_group setFormation "COLUMN";
_group setVariable ["VCM_NORESCUE", true, true];
private _vehicles = [];
private _trucks = [];

{
    _x params ["_class", "_isTruck"];
    ([_route, (count _classes - 1 - _forEachIndex) * 22] call OT_fnc_operationRouteSlot) params ["_pos", "_dir"];
    private _vehicle = createVehicle [_class, _pos, [], 0, "NONE"];
    _vehicle setDir _dir;
    _vehicle setVectorUp (surfaceNormal _pos);
    _vehicle setVariable ["garrison", "OPERATION", false];
    _vehicles pushBack _vehicle;
    _objects pushBack _vehicle;

    private _crewGroup = createVehicleCrew _vehicle;
    private _crew = crew _vehicle;
    _crew joinSilent _group;
    {
        [_op, _x] call OT_fnc_operationInitSoldier;
    } forEach _crew;
    if (!isNull _crewGroup && { _crewGroup isNotEqualTo _group }) then { deleteGroup _crewGroup };
    _group addVehicle _vehicle;

    if (_isTruck) then {
        _trucks pushBack _vehicle;
        clearItemCargoGlobal _vehicle;
        clearWeaponCargoGlobal _vehicle;
        clearMagazineCargoGlobal _vehicle;
        clearBackpackCargoGlobal _vehicle;
        _vehicle addItemCargoGlobal ["ACE_fieldDressing", 20];
        _vehicle addItemCargoGlobal ["ACE_morphine", 5];
        _vehicle addItemCargoGlobal ["ToolKit", 1];
        _vehicle addMagazineCargoGlobal ["HandGrenade", 6];

        for "_i" from 1 to (2 + (server getVariable ["OT_difficulty", 1])) do {
            private _guard = [_op, _group, _pos, 3] call OT_fnc_operationCreateGuard;
            _guard assignAsCargo _vehicle;
            _guard moveInCargo _vehicle;
            if (_i isEqualTo 1) then {
                // What the soldiers use themselves, so it fits every faction
                private _weapon = primaryWeapon _guard;
                private _magazine = (primaryWeaponMagazine _guard) param [0, ""];
                if (_weapon isNotEqualTo "") then { _vehicle addWeaponCargoGlobal [_weapon, 2] };
                if (_magazine isNotEqualTo "") then { _vehicle addMagazineCargoGlobal [_magazine, 24] };
            };
        };
    };
    {
        _x addCuratorEditableObjects [[_vehicle], true];
    } forEach allCurators;
    sleep 0.4;
} forEach _classes;

{
    private _driver = driver _x;
    _driver disableAI "AUTOCOMBAT";
    _x setConvoySeparation 25;
    _x forceFollowRoad true;
    _x limitSpeed 40;
} forEach _vehicles;
private _leader = driver (_vehicles select 0);
_group selectLeader _leader;
_group setBehaviour "SAFE";

// Many short legs, so that the AI can't choose another way
private _length = [_route, _route select -1] call OT_fnc_operationRouteDistance;
private _legs = [];
for "_distance" from 250 to (_length - 100) step 250 do {
    _legs pushBack [([_route, _distance] call OT_fnc_operationRouteSlot) select 0, 40];
};
_legs pushBack [_route select -1, 20];
{
    _x params ["_pos", "_radius"];
    private _wp = _group addWaypoint [_pos, 0];
    _wp setWaypointType "MOVE";
    _wp setWaypointFormation "COLUMN";
    _wp setWaypointBehaviour "SAFE";
    _wp setWaypointSpeed "LIMITED";
    _wp setWaypointCompletionRadius _radius;
} forEach _legs;
_group deleteGroupWhenEmpty true;

_op set ["group", _group];
_op set ["vehicles", _vehicles];
_op set ["truckVehicles", _trucks];
_op set ["spawnTime", time];
_op set ["lastMove", time];
_op set ["lastPos", getPosATL (_trucks select 0)];
_op set ["nudged", false];
_op set ["nextReport", time];
_op set ["ready", true];

"The supply convoy is on the road" remoteExec ["OT_fnc_notifyGood", 0, false];
