/*
    Description:
    Finds out where a job wants the players to be right now. It can change while a job is running,
    see OT_fnc_jobUpdate.

    Parameters:
        _id: STRING - ID of the job
        _job: ARRAY - Job, see the files in the missions folder

    Usage: [_id, _job] call OT_fnc_jobPos;

    Returns: ARRAY - Position, empty if it has none
*/

params ["_id", "_job"];
_job params ["", ["_markerPos", []]];

private _pos = spawner getVariable [format ["OT_jobPos%1", _id], []];
if (_pos isEqualTo []) then { _pos = _markerPos };
_pos;
