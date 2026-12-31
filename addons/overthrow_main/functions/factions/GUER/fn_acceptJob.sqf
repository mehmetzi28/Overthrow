closeDialog 0;
private _id = OT_jobShowingID;
private _job = OT_jobShowing;
private _expiry = OT_jobShowingExpiry;

if (_expiry isEqualTo 0) then {
    spawner setVariable [format ["OT_jobNoExpire%1", _id], false, true];
};

private _activeJobIds = spawner getVariable ["OT_activeJobIds", []];
if (_id in _activeJobIds) exitWith { "Somebody else has just taken this job" call OT_fnc_notifyMinor };
_activeJobIds pushBack _id;
spawner setVariable ["OT_activeJobIds", _activeJobIds, true];
spawner setVariable [format ["OT_jobRunner%1", _id], clientOwner, true];

private _active = spawner getVariable ["OT_activeJobs", []];
private _j = [_id, _job, 1, _expiry];
_active pushBack _j;
spawner setVariable ["OT_activeJobs", _active, true];
"Job accepted. The white marker shows where to go, and the 'Jobs' screen what to do" call OT_fnc_notifyMinor;
// Before it starts, because the job can move the waypoint
[_id, _job] call OT_fnc_jobFollow;
_j spawn OT_fnc_startJob;
