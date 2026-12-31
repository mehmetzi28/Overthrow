params ["_id", "_job", "_repeat", "_expires"];
_job params ["_info", "_markerPos", "_setup", "_fail", "_success", "_end", "_jobparams"];
private _given = count _jobparams;
if !(_jobparams call _setup) exitWith {
    private _active = spawner getVariable ["OT_activeJobs", []];
    private _idx = -1;
    {
        _x params ["_cid"];
        if (_cid == _id) exitWith { _idx = _forEachIndex };
    } forEach _active;
    if (_idx > -1) then {
        _active deleteAt _idx;
        spawner setVariable ["OT_activeJobs", _active, true];
    };

    _active = spawner getVariable ["OT_activeJobIds", []];
    _active deleteAt (_active find _id);
    spawner setVariable ["OT_activeJobIds", _active, true];
    [_id] remoteExec ["OT_fnc_jobTrack", 0, false];
    [_id] call OT_fnc_jobReset;
};

// What the setup spawned, so that the server can clean it up if this player leaves. Only what it
// added to the parameters, the others can hold things that don't belong to the job
private _things = (flatten (_jobparams select [_given, count _jobparams])) select {
    (_x isEqualType objNull || { _x isEqualType grpNull }) && { !isNull _x };
};
if (_things isNotEqualTo []) then {
    spawner setVariable [format ["OT_jobThings%1", _id], _things, true];
};

[
    {
        params ["_id", "_job", "_repeat", "_info", "_markerPos", "_setup", "_fail", "_success", "_end", "_jobparams", "_expires"];

        private _done = false;
        spawner setVariable [format ["OT_jobRemain%1", _id], _expires * 60, true];

        if (_expires < 1) then {
            spawner setVariable [format ["OT_jobNoExpire%1", _id], true, true];
        };
        [
            {
                (_this select 0) params ["_done", "_id", "_job", "_repeat", "", "", "", "_fail", "_success", "_end", "_jobparams", "_expires", "_lastdate"];
                private _handle = _this select 1;
                private _remains = spawner getVariable [format ["OT_jobRemain%1", _id], 0];
                if (!_done) then {
                    private _date = call OT_fnc_datestamp;
                    _remains = _remains - (_date - _lastdate);
                    (_this select 0) set [12, _date]; //updates _lastdate
                    if (_expires < 1) then { _remains = 1 };
                    private _wassuccess = false;
                    private _dropped = false;
                    if (call {
                        if (spawner getVariable [format ["OT_jobDrop%1", _id], false]) exitWith {
                            _dropped = true;
                            true;
                        };
                        if (_remains <= 0) exitWith {
                            _wassuccess = false;
                            true;
                        };
                        if (_jobparams call _success) exitWith {
                            _wassuccess = true;
                            true;
                        };
                        if (_jobparams call _fail) exitWith {
                            _wassuccess = false;
                            true;
                        };
                        false;
                    }) then {
                        _jobparams pushBack _wassuccess;
                        _jobparams call _end;
                        private _active = spawner getVariable ["OT_activeJobs", []];
                        private _idx = -1;
                        {
                            _x params ["_cid"];
                            if (_cid == _id) exitWith { _idx = _forEachIndex };
                        } forEach _active;
                        if (_idx > -1) then {
                            _active deleteAt _idx;
                            spawner setVariable ["OT_activeJobs", _active, true];
                        };

                        _active = spawner getVariable ["OT_activeJobIds", []];
                        _active deleteAt (_active find _id);
                        spawner setVariable ["OT_activeJobIds", _active, true];

                        if (_wassuccess) then {
                            format ["Job completed: %1", (_job select 0) select 0] remoteExec ["OT_fnc_notifyGood", 0, false];
                        } else {
                            private _what = call {
                                if (_dropped) exitWith { "Job given up: %1" };
                                if (_remains > 0) exitWith { "Job failed: %1" };
                                "Job expired: %1";
                            };
                            format [_what, (_job select 0) select 0] remoteExec ["OT_fnc_notifyBad", 0, false];
                        };
                        [_id] remoteExec ["OT_fnc_jobTrack", 0, false];
                        [_id] call OT_fnc_jobReset;

                        if (_remains > 0 && !_dropped) then {
                            if (_repeat < 1) then {
                                private _completed = server getVariable ["OT_completedJobIds", []];
                                _completed pushBack _id;
                                server setVariable ["OT_completedJobIds", _completed];
                            };
                        };

                        [_handle] call CBA_fnc_removePerFrameHandler;
                    };
                    // Counts in-game minutes, so most of the time it's still the same
                    private _remainVar = format ["OT_jobRemain%1", _id];
                    if ((spawner getVariable [_remainVar, -1]) isNotEqualTo _remains) then {
                        spawner setVariable [_remainVar, _remains, true];
                    };
                };
            },
            2,
            [_done, _id, _job, _repeat, _info, _markerPos, _setup, _fail, _success, _end, _jobparams, _expires, call OT_fnc_datestamp]
        ] call CBA_fnc_addPerFrameHandler;
    },
    [_id, _job, _repeat, _info, _markerPos, _setup, _fail, _success, _end, _jobparams, _expires],
    5
] call CBA_fnc_waitAndExecute;
