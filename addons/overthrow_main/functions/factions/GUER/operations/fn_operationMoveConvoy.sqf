/*
    Description:
    Puts a convoy that is stuck back on the road a bit further ahead. Does nothing if a player is
    close enough to see it.

    Parameters:
        _op: HASHMAP - Operation
        _soldiers: ARRAY - Its living soldiers

    Usage: [_op, _soldiers] call OT_fnc_operationMoveConvoy;

    Returns: BOOL - Was it moved
*/

params ["_op", "_soldiers"];

private _route = _op get "route";
private _stopped = _op get "stopped";
private _vehicles = (_op get "vehicles") select { alive _x && { !(_x in _stopped) } };
private _players = allPlayers - (entities "HeadlessClient_F");
private _group = _op get "group";

private _start = ([_route, getPosATL (_vehicles select 0)] call OT_fnc_operationRouteDistance) + 60;
private _slots = _vehicles apply {
    private _index = _vehicles find _x;
    [_route, _start + ((count _vehicles - 1 - _index) * 22)] call OT_fnc_operationRouteSlot;
};
private _places = (_vehicles apply { getPosATL _x }) + (_slots apply { _x select 0 });
private _seen = _players findIf {
    private _player = _x;
    _places findIf { (_player distance2D _x) < 1000 } isNotEqualTo -1;
} isNotEqualTo -1;
if (_seen) exitWith { false };

private _onFoot = _soldiers select { isNull objectParent _x };
{
    (_slots select _forEachIndex) params ["_pos", "_dir"];
    private _vehicle = _x;
    _vehicle setDamage 0;
    _vehicle setFuel 1;
    _vehicle setDir _dir;
    _vehicle setPosATL [_pos select 0, _pos select 1, 0.2];
    _vehicle setVectorUp (surfaceNormal _pos);
    _vehicle setVelocity [0, 0, 0];

    // A vehicle without a driver would hold up the others
    if (!alive driver _vehicle && { _onFoot isNotEqualTo [] }) then {
        private _driver = _onFoot deleteAt 0;
        if (!isNull driver _vehicle) then { moveOut (driver _vehicle) };
        _driver assignAsDriver _vehicle;
        _driver moveInDriver _vehicle;
        _driver disableAI "AUTOCOMBAT";
    };
} forEach _vehicles;
{
    private _unit = _x;
    private _free = _vehicles findIf { (_x emptyPositions "cargo") > 0 };
    if (_free isNotEqualTo -1) then {
        _unit assignAsCargo (_vehicles select _free);
        _unit moveInCargo (_vehicles select _free);
    };
} forEach _onFoot;

// Skip the waypoints that are behind it now
private _ahead = (waypoints _group) findIf {
    ([_route, waypointPosition _x] call OT_fnc_operationRouteDistance) > (_start + (count _vehicles * 22));
};
if (_ahead isEqualTo -1) then { _ahead = count waypoints _group - 1 };
_group setCurrentWaypoint [_group, _ahead];
diag_log "Overthrow: A convoy was stuck and has been moved ahead";
true;
