/*
    Description:
    Tracks a job: it gets a marker on the map and a waypoint, which move along when the job has a next
    place to go to. A player tracks one job at a time, the other ones are not on the map.

    Parameters:
        _id: STRING - ID of the job
        _job: ARRAY - Job, see the files in the missions folder

    Usage: [_id, _job] call OT_fnc_jobFollow;

    Returns: Nothing
*/

params ["_id", "_job"];

OT_missionMarker = nil;
OT_trackedJob = _id;
OT_trackedJobTitle = (_job select 0) select 0;
[_id, [_id, _job] call OT_fnc_jobPos] call OT_fnc_jobTrack;
