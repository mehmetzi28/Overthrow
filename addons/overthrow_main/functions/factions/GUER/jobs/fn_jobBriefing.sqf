/*
    Description:
    Describes a job for the offer and for the Jobs screen, always in the same order: the story, what
    to do, where, what it pays, how long it takes and when it fails. Runs on the machine of a player.

    Parameters:
        _id: STRING - ID of the job
        _job: ARRAY - Job, see the files in the missions folder. The first element is
            [title, story, steps (optional), reward (optional), how it fails (optional)]
        _minutes: NUMBER - Minutes left on the clock in the game, 0 if there is no limit
        _progress: STRING - How far it is (optional)

    Usage: [_id, _job, 360] call OT_fnc_jobBriefing;

    Returns: STRING - Structured text
*/

params ["_id", "_job", "_minutes", ["_progress", ""]];
_job params ["_info"];
_info params ["_title", "_story", ["_steps", []], ["_reward", ""], ["_fails", ""]];

private _lines = [format ["<t align='center' size='1.1'>%1</t><br/>", _title]];
if (_progress isNotEqualTo "") then {
    _lines pushBack format ["<t size='0.85' color='#ffb400'>Now: %1</t><br/>", _progress];
};
_lines pushBack format ["<t size='0.8'>%1</t><br/>", _story];

if (_steps isNotEqualTo []) then {
    private _list = ["<t size='0.8' color='#a0d0ff'>What to do</t>"];
    {
        _list pushBack format ["<t size='0.8'>%1. %2</t>", _forEachIndex + 1, _x];
    } forEach _steps;
    _lines pushBack ((_list joinString "<br/>") + "<br/>");
};

private _facts = [];
private _pos = [_id, _job] call OT_fnc_jobPos;
if (_pos isNotEqualTo []) then {
    private _directions = ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"];
    _facts pushBack [
        "Where",
        format [
            "%1, %2 to the %3",
            _pos call OT_fnc_nearestTown,
            [player distance2D _pos] call OT_fnc_jobDistanceText,
            _directions select ((round ((player getDir _pos) / 45)) % 8)
        ]
    ];
};
if (_reward isNotEqualTo "") then { _facts pushBack ["Reward", _reward] };
if (_minutes > 0) then {
    private _text = format ["%1 h %2 min in the game", floor (_minutes / 60), floor (_minutes % 60)];
    if (timeMultiplier > 1) then {
        _text = format ["%1 (about %2 real minutes)", _text, ceil (_minutes / timeMultiplier)];
    };
    _facts pushBack ["Time left", _text];
} else {
    _facts pushBack ["Time left", "No limit"];
};
if (_fails isNotEqualTo "") then { _facts pushBack ["Fails if", _fails] };

_lines pushBack ((_facts apply { format ["<t size='0.8'><t color='#a0d0ff'>%1:</t> %2</t>", _x select 0, _x select 1] }) joinString "<br/>");
_lines joinString "<br/>";
