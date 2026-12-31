closeDialog 0;
private _gotjob = false;
private _activeJobs = spawner getVariable ["OT_activeJobIds", []];
private _completed = server getVariable ["OT_completedJobIds", []];
private _params = [];
private _id = "";
private _jobcode = {};
private _faction = OT_interactingWith getVariable ["faction", ""];
private _expiry = 0;
private _pos = getPos player;
private _standing = server getVariable [format ["standing%1", _faction], 0];
private _inSpawnDistance = true;
private _town = _pos call OT_fnc_nearestTown;
private _stability = server getVariable [format ["stability%1", _town], 100];
private _population = server getVariable [format ["population%1", _town], 50];

{
    _x params ["_name", ["_target", ""], "_condition", "_code", "", "", "_expires"];
    _jobcode = _code;
    _expiry = _expires;
    call {
        if ((toLowerANSI _target) isEqualTo "faction") exitWith {
            _id = format ["%1-%2", _name, _faction];
            if (([_inSpawnDistance, _standing, _town, _stability, _population] call _condition) && !(_id in _completed) && !(_id in _activeJobs) && !(_id in OT_jobsOffered)) then {
                _gotjob = true;
                _params = [_faction];
            };
        };
    };
    if (_gotjob) exitWith {};
} forEach ([OT_allJobs, [], { random 100 }, "ASCEND", { _x select 7 }] call BIS_fnc_sortBy);

if !(_gotjob) exitWith {
    [OT_interactingWith, player, ["We don't have any more jobs at the moment."]] spawn OT_fnc_doConversation;
};

// No place for this one, try another
if !([_id, _params, _jobcode, _expiry, "faction"] call OT_fnc_jobShowOffer) then {
    call OT_fnc_requestJobFaction;
};
