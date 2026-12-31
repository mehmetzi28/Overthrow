closeDialog 0;
private _gotjob = false;
private _activeJobs = spawner getVariable ["OT_activeJobIds", []];
private _completed = server getVariable ["OT_completedJobIds", []];
private _params = [];
private _id = "";
private _jobcode = {};
private _expiry = 0;
{
    _x params ["_name", ["_target", ""], "_condition", "_code", "", "", "_expires"];
    _jobcode = _code;
    _expiry = _expires;
    call {
        if ((toLowerANSI _target) isEqualTo "base") exitWith {
            //get the closest base
            private _nearest = player call OT_fnc_nearestObjectiveNoComms;
            _nearest params ["_loc", "_base"];
            private _inSpawnDistance = [_loc] call OT_fnc_inSpawnDistance;
            _id = format ["%1-%2", _name, _base];
            private _stability = server getVariable [format ["stability%1", _loc call OT_fnc_nearestTown], 100];
            if (([_inSpawnDistance, _base, _stability] call _condition) && !(_id in _completed) && !(_id in _activeJobs) && !(_id in OT_jobsOffered)) then {
                _gotjob = true;
                _params = [_base, _loc];
            };
        };
        if ((toLowerANSI _target) isEqualTo "town") exitWith {
            //get the town we're in
            private _nearest = player call OT_fnc_nearestTown;
            private _loc = server getVariable _nearest;
            private _inSpawnDistance = [_loc] call OT_fnc_inSpawnDistance;
            _id = format ["%1-%2", _name, _nearest];
            private _stability = server getVariable [format ["stability%1", _nearest], 100];
            if (([_inSpawnDistance, _stability, _nearest] call _condition) && !(_id in _completed) && !(_id in _activeJobs) && !(_id in OT_jobsOffered)) then {
                _gotjob = true;
                _params = [_nearest];
            };
        };
    };
    if (_gotjob) exitWith {};
} forEach ([OT_allJobs, [], { random 100 }, "ASCEND", { _x select 7 }] call BIS_fnc_sortBy);

if !(_gotjob) exitWith {
    [OT_interactingWith, player, ["I don't have any more jobs at the moment, I'm sorry. Maybe try a different town?"]] spawn OT_fnc_doConversation;
};

// No place for this one, try another
if !([_id, _params, _jobcode, _expiry, "resistance"] call OT_fnc_jobShowOffer) then {
    call OT_fnc_requestJobResistance;
};
