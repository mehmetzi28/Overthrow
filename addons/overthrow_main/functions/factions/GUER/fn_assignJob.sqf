params ["_id", "_jobdef", "_params"];

_jobdef params ["_name", "_target", "_condition", "_code", "_repeat", "_chance", "_expires"];

private _active = spawner getVariable ["OT_activeJobs", []];
private _job = [_id, _params] call _code;
// The job couldn't find a place, another one can try later
if (isNil "_job" || { _job isEqualTo [] }) exitWith {
    private _ids = spawner getVariable ["OT_activeJobIds", []];
    _ids deleteAt (_ids find _id);
    spawner setVariable ["OT_activeJobIds", _ids, false];
};
private _j = [_id, _job, _repeat, _expires];
_active pushBack _j;

spawner setVariable ["OT_activeJobs", _active, true];

private _activeJobIds = spawner getVariable ["OT_activeJobIds", []];
// It can be there already, and then it would stay after the job and the same one would never come back
_activeJobIds pushBackUnique _id;
// Players check it, so they don't get offered a job that is running already
spawner setVariable ["OT_activeJobIds", _activeJobIds, true];

_j spawn OT_fnc_startJob;
