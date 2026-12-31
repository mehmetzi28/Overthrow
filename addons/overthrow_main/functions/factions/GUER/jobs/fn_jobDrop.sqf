/*
    Description:
    Gives up the job that is selected in the Jobs screen. Has to be clicked twice.

    Parameters:
        -

    Usage: [] call OT_fnc_jobDrop;

    Returns: Nothing
*/

disableSerialization;
private _display = findDisplay 8000;
private _list = _display displayCtrl 1500;
private _sel = lbCurSel _list;
if (_sel isEqualTo -1) exitWith {};

private _id = _list lbData _sel;
if (_id isEqualTo "") exitWith {};

if ((missionNamespace getVariable ["OT_jobDropping", ""]) isNotEqualTo _id) exitWith {
    OT_jobDropping = _id;
    (_display displayCtrl 1602) ctrlSetText "Sure?";
};

OT_jobDropping = "";
// Whoever runs the job ends it, see OT_fnc_startJob
spawner setVariable [format ["OT_jobDrop%1", _id], true, true];
closeDialog 0;
