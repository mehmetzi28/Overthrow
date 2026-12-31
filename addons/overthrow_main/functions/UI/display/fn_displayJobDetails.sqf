params ["_ctrl", "_index"];

disableSerialization;
if (_index < 0) exitWith {};

private _id = _ctrl lbData _index;
private _job = [];
{
    _x params ["_jobid", "_j"];
    if (_jobid isEqualTo _id) exitWith { _job = _j };
} forEach (spawner getVariable ["OT_activeJobs", []]);

private _display = ctrlParent _ctrl;
OT_jobDropping = "";
(_display displayCtrl 1602) ctrlSetText "Give Up";

if (_job isNotEqualTo []) then {
    private _minutes = if (spawner getVariable [format ["OT_jobNoExpire%1", _id], false]) then {
        0;
    } else {
        spawner getVariable [format ["OT_jobRemain%1", _id], 0];
    };
    private _progress = spawner getVariable [format ["OT_jobProgress%1", _id], ""];

    (_display displayCtrl 1100) ctrlSetStructuredText parseText ([_id, _job, _minutes, _progress] call OT_fnc_jobBriefing);
};
