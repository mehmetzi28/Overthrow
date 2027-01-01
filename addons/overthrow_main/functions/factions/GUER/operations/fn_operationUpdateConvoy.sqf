/*
    Description:
    Watches the convoy: which trucks were stopped, did it arrive, and is it stuck. Runs every
    2 seconds on the server.

    Parameters:
        _op: HASHMAP - Operation

    Returns: Nothing
*/

params ["_op"];

private _trucks = _op get "truckVehicles";
private _stopped = _op get "stopped";
private _route = _op get "route";
private _group = _op get "group";
private _soldiers = (_op get "objects") select { _x isKindOf "CAManBase" && { alive _x } };

{
    if (_x in _stopped) then { continue };
    private _taken = (crew _x) findIf { alive _x && { isPlayer _x || { (side group _x) isEqualTo independent } } } isNotEqualTo -1;
    if (!alive _x || _taken || { _soldiers isEqualTo [] }) then {
        _stopped pushBack _x;
        format ["Supply truck stopped (%1 of %2)", count _stopped, count _trucks] remoteExec ["OT_fnc_notifyGood", 0, false];
    };
} forEach _trucks;
if (count _stopped isEqualTo count _trucks) exitWith {
    _op set ["status", "success"];
};

private _active = _trucks - _stopped;
private _end = _route select -1;
private _arrived = _active findIf { (_x distance2D _end) < 60 && { alive driver _x } } isNotEqualTo -1;
// Something went wrong if it is still on the way after 40 minutes
if (_arrived || { time - (_op get "spawnTime") > 2400 }) exitWith {
    _op set ["status", "fail"];
};

private _truck = _active select 0;
private _pos = getPosATL _truck;

// Scouts report where it is
if (time >= (_op get "nextReport")) then {
    _op set ["nextReport", time + 30];
    private _marker = _op getOrDefault ["reportMarker", ""];
    if (_marker isEqualTo "") then {
        _marker = createMarker [format ["%1-convoy", _op get "id"], _pos];
        _marker setMarkerTypeLocal "mil_dot";
        _marker setMarkerColorLocal "ColorRed";
        _marker setMarkerAlphaLocal 0;
        _marker setMarkerText "Convoy last seen";
        _op set ["reportMarker", _marker];
        (_op get "markers") pushBack _marker;
        spawner setVariable [format ["OT_jobMarkers%1", _op get "id"], _op get "markers", true];
    } else {
        // This sends the whole marker, and the host may have it visible
        _marker setMarkerAlphaLocal 0;
        _marker setMarkerPos _pos;
    };
};

// Help it if it is stuck, but not while it is being attacked
if ((_pos distance2D (_op get "lastPos")) > 15 || { behaviour leader _group in ["COMBAT", "STEALTH"] }) exitWith {
    _op set ["lastPos", _pos];
    _op set ["lastMove", time];
    _op set ["nudged", false];
};
private _waiting = time - (_op get "lastMove");
if (_waiting > 45 && { !(_op get "nudged") }) exitWith {
    _op set ["nudged", true];
    {
        _x doFollow leader _group;
    } forEach ((units _group) - [leader _group]);
    private _next = (currentWaypoint _group) min (count waypoints _group - 1);
    _group setCurrentWaypoint [_group, _next];
};
if (_waiting > 90) then {
    _op set ["lastMove", time];
    _op set ["nudged", false];
    [_op, _soldiers] call OT_fnc_operationMoveConvoy;
    _op set ["lastPos", getPosATL _truck];
};
