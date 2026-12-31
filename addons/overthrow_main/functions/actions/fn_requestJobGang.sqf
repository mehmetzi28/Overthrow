closeDialog 0;
private _gotjob = false;
private _activeJobs = spawner getVariable ["OT_activeJobIds", []];
private _completed = server getVariable ["OT_completedJobIds", []];
private _params = [];
private _id = "";
private _jobcode = {};
private _gangid = OT_interactingWith getVariable ["OT_gangid", -1];
private _gang = OT_civilians getVariable [format ["gang%1", _gangid], []];
private _expiry = 0;
{
    _x params ["_name", ["_target", ""], "_condition", "_code", "", "", "_expires"];
    _jobcode = _code;
    _expiry = _expires;
    call {
        if ((toLowerANSI _target) isEqualTo "gang") exitWith {
            _id = format ["%1-%2", _name, _gangid];
            if (([_gang] call _condition) && !(_id in _completed) && !(_id in _activeJobs) && !(_id in OT_jobsOffered)) then {
                _gotjob = true;
                _params = [_gangid];
            };
        };
    };
    if (_gotjob) exitWith {};
} forEach ([OT_allJobs, [], { random 100 }, "ASCEND", { _x select 7 }] call BIS_fnc_sortBy);

if !(_gotjob) exitWith {
    [OT_interactingWith, player, ["We don't have any more jobs at the moment."]] spawn OT_fnc_doConversation;
};

// No place for this one, try another
if !([_id, _params, _jobcode, _expiry, "gang"] call OT_fnc_jobShowOffer) then {
    call OT_fnc_requestJobGang;
};
