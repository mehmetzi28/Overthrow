/*
    Description:
    Plans a convoy ambush: the route, when it leaves and what the players are told.

    Parameters:
        _op: HASHMAP - Operation
        _anchor: ARRAY - Position to stay close to

    Returns: BOOL - Was a route found
*/

params ["_op", "_anchor"];

private _route = [_anchor] call OT_fnc_operationFindRoute;
if (_route isEqualTo []) exitWith { false };

private _pos = _route select floor (count _route / 2);
private _end = _route select -1;
private _diff = server getVariable ["OT_difficulty", 1];
private _trucks = [1, 2, 2] select _diff;
private _escorts = [1, 1, 2] select _diff;

// 12 minutes to get ready, on a clock that may run faster than the real one
private _wait = round (12 * timeMultiplier);
_op set ["departure", (call OT_fnc_datestamp) + _wait];
_op set ["latestDeparture", time + 900];
private _clock = [(dayTime + (_wait / 60)) % 24, "HH:MM"] call BIS_fnc_timeToString;

_op set ["route", _route];
_op set ["pos", _pos];
_op set ["trucks", _trucks];
_op set ["escorts", _escorts];
_op set ["stopped", []];
_op set ["title", format ["Ambush the convoy near %1", _pos call OT_fnc_nearestTown]];
_op set [
    "description",
    format [
        "A NATO supply convoy drives from %1 to %2 along the orange line on your map. It leaves at about %3.<br/><br/>Goal: stop %4 supply truck(s) before they arrive. Destroy them, drive off with them, or kill all soldiers. Expect %5 armed escort(s).<br/><br/>The marked ambush point is only a suggestion, any place on the route will do.<br/><br/>Reward: $1500 for each truck and what is loaded on it, +5 support. Players who are there share the money",
        (_route select 0) call OT_fnc_nearestTown,
        _end call OT_fnc_nearestTown,
        _clock,
        _trucks,
        _escorts
    ]
];
_op set [
    "icons",
    [
        ["start", _route select 0, "mil_start", "ColorOrange", format ["Convoy leaves at %1", _clock]],
        ["ambush", _pos, "mil_ambush", "ColorOrange", "Ambush point"],
        ["end", _end, "mil_end", "ColorOrange", "Convoy destination"]
    ]
];
true;
