disableSerialization;
private _sel = lbCurSel 1500;
if (_sel isEqualTo -1) exitWith {};

private _id = lbData [1500, _sel];
private _job = [];
{
    _x params ["_jobid", "_j"];
    if (_jobid isEqualTo _id) exitWith { _job = _j };
} forEach (spawner getVariable ["OT_activeJobs", []]);

if (_job isNotEqualTo []) then {
    [_id, _job] call OT_fnc_jobFollow;
    format ["Tracking: %1", (_job select 0) select 0] call OT_fnc_notifyMinor;
};
