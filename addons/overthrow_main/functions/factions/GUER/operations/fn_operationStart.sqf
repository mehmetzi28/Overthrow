/*
    Description:
    Prepares an operation near a player and adds it to the job list. Soldiers and vehicles appear
    later. Has to run on the server, in a scheduled environment.

    Parameters:
        _type: STRING - "convoy", "rescue" or "sabotage"
        _player: OBJECT - Player to find a place for

    Usage: ["rescue", _player] call OT_fnc_operationStart;

    Returns: STRING - Why it couldn't start, empty if it did
*/

params ["_type", "_player"];

if (OT_operationSearching) exitWith { "Somebody else is asking for an operation right now, try again in a moment" };
if (count OT_operations >= 2) exitWith { "There are two operations already, finish one of them first" };
if ((values OT_operations) findIf { (_x get "type") isEqualTo _type } isNotEqualTo -1) exitWith { "There is an operation like this already, look at your jobs" };
private _wait = (OT_operationCooldowns getOrDefault [_type, 0]) - time;
if (_wait > 0) exitWith { format ["NATO is on the alert after the last one, try again in %1 minutes", ceil (_wait / 60)] };

OT_operationSearching = true;

private _anchor = getPosATL _player;
_anchor set [2, 0];
OT_operationCounter = OT_operationCounter + 1;
private _id = format ["operation-%1", OT_operationCounter];
private _op = createHashMapFromArray [
    ["id", _id],
    ["type", _type],
    ["status", "active"],
    ["spawned", false],
    ["ready", false],
    ["objects", []],
    ["markers", []]
];

private _found = switch (_type) do {
    case "convoy": { [_op, _anchor] call OT_fnc_operationPlanConvoy };
    case "rescue": { [_op, _anchor] call OT_fnc_operationPlanRescue };
    case "sabotage": { [_op, _anchor] call OT_fnc_operationPlanSabotage };
    default { false };
};

if !(_found) exitWith {
    OT_operationSearching = false;
    "There is no suitable place for that near you, try again somewhere else";
};

private _pos = _op get "pos";
_op set ["town", _pos call OT_fnc_nearestTown];
OT_operations set [_id, _op];
{
    _x params ["_suffix", "_markerPos", "_icon", "_color", "_text"];
    private _marker = format ["%1-%2", _id, _suffix];
    createMarkerLocal [_marker, _markerPos];
    _marker setMarkerShapeLocal "ICON";
    _marker setMarkerTypeLocal _icon;
    _marker setMarkerColorLocal _color;
    // Only shown to players who track it, see OT_fnc_mapHandler
    _marker setMarkerAlphaLocal 0;
    _marker setMarkerText _text;
    (_op get "markers") pushBack _marker;
} forEach (_op get "icons");
if (_type isEqualTo "convoy") then {
    private _marker = format ["%1-route", _id];
    private _line = [];
    {
        _line append [_x select 0, _x select 1];
    } forEach (_op get "route");
    createMarkerLocal [_marker, _pos];
    _marker setMarkerShapeLocal "POLYLINE";
    _marker setMarkerColorLocal "ColorOrange";
    _marker setMarkerAlphaLocal 0;
    _marker setMarkerPolyline _line;
    (_op get "markers") pushBack _marker;
};

spawner setVariable [format ["OT_jobMarkers%1", _id], _op get "markers", true];

// A convoy has its own schedule. The others end after 8 hours in the game
private _expires = [8, 0] select (_type isEqualTo "convoy");
[_id, [_type, "", {}, OT_fnc_operationJob, 1, 0, _expires], []] call OT_fnc_assignJob;
OT_operationSearching = false;

format ["New operation: %1. Track it in your jobs to see it on the map", _op get "title"] remoteExec ["OT_fnc_notifyGood", 0, false];
diag_log format ["Overthrow: Operation %1 (%2) at %3", _id, _type, _pos];
"";
