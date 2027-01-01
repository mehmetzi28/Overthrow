closeDialog 0;
createDialog "OT_dialog_jobs";
disableSerialization;

OT_jobDropping = "";

private _display = findDisplay 8000;
private _list = _display displayCtrl 1500;

// Closest first
private _jobs = (spawner getVariable ["OT_activeJobs", []]) apply {
    _x params ["_id", "_job"];
    private _pos = [_id, _job] call OT_fnc_jobPos;
    // Some jobs have no place
    private _distance = if (_pos isEqualTo []) then { 1e9 } else { player distance2D _pos };
    [
        _distance,
        (_job select 0) select 0,
        _id
    ];
};
_jobs sort true;

{
    _x params ["_distance", "_title", "_id"];

    private _where = ["", format ["  (%1)", [_distance] call OT_fnc_jobDistanceText]] select (_distance < 1e9);
    private _isTracked = _id isEqualTo (missionNamespace getVariable ["OT_trackedJob", ""]);
    private _idx = _list lbAdd (_title + _where + (["", "  [Tracked]"] select _isTracked));
    _list lbSetData [_idx, _id];

    // Running out
    private _remains = spawner getVariable [format ["OT_jobRemain%1", _id], 1e9];
    if (_remains < 60 && { !(spawner getVariable [format ["OT_jobNoExpire%1", _id], false]) }) then {
        _list lbSetColor [_idx, [1, 0.7, 0, 1]];
    };
} forEach _jobs;

if (_jobs isEqualTo []) then {
    {
        ctrlEnable [_x, false];
    } forEach [1600, 1602];
    (_display displayCtrl 1100) ctrlSetStructuredText parseText "<t align='center' size='1.1'>No jobs</t><br/><br/><t size='0.8'>Talk to one of these people and ask if they have a job for you:<br/><br/>- Gun dealers: work for the resistance<br/>- Shopkeepers: deliveries and lost goods<br/>- Faction representatives: work that improves your standing with them<br/>- Gang leaders: work that improves your reputation with them<br/><br/>Some jobs also show up here on their own.</t>";
} else {
    _list lbSetCurSel 0;
};
