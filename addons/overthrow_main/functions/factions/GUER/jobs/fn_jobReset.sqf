/*
    Description:
    Forgets the progress of a job, so that it doesn't show up in the next job with the same ID.

    Parameters:
        _id: STRING - ID of the job

    Usage: [_id] call OT_fnc_jobReset;

    Returns: Nothing
*/

params ["_id"];

{
    private _name = format [_x, _id];
    if (!isNil { spawner getVariable _name }) then {
        spawner setVariable [_name, nil, true];
    };
} forEach ["OT_jobProgress%1", "OT_jobPos%1", "OT_jobRadius%1", "OT_jobDrop%1", "OT_jobRunner%1", "OT_jobThings%1", "OT_jobMarkers%1"];
