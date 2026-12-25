disableSerialization;

server setVariable ["generals", [getPlayerUID player], true];

private _diff = server getVariable ["OT_difficulty", 1];
private _ft = server getVariable ["OT_fastTravelType", 1];
private _ftr = server getVariable ["OT_fastTravelRules", _diff];

// This runs again after every button press, but the list only needs filling once
private _combo = (findDisplay 8099) displayCtrl 2100;
if (lbSize _combo isEqualTo 0) then {
    private _current = server getVariable ["OT_enemyFaction", OT_lobbyFaction];
    private _selected = 0;
    {
        _x params ["_cls", "_title", "_flag"];
        private _index = _combo lbAdd _title;
        _combo lbSetData [_index, _cls];
        _combo lbSetTooltip [_index, _cls];
        if (_flag isNotEqualTo "") then { _combo lbSetPicture [_index, _flag] };
        if (_cls isEqualTo _current) then { _selected = _index };
    } forEach (call OT_fnc_getEnemyFactions);
    _combo lbSetCurSel _selected;
};

if (_diff isEqualTo 0) then {
    (findDisplay 8099) displayCtrl 1600 ctrlSetTextColor [0, 0.8, 0, 1];
    (findDisplay 8099) displayCtrl 1601 ctrlSetTextColor [1, 1, 1, 1];
    (findDisplay 8099) displayCtrl 1602 ctrlSetTextColor [1, 1, 1, 1];
};
if (_diff isEqualTo 1) then {
    (findDisplay 8099) displayCtrl 1600 ctrlSetTextColor [1, 1, 1, 1];
    (findDisplay 8099) displayCtrl 1601 ctrlSetTextColor [0, 0.8, 0, 1];
    (findDisplay 8099) displayCtrl 1602 ctrlSetTextColor [1, 1, 1, 1];
};
if (_diff isEqualTo 2) then {
    (findDisplay 8099) displayCtrl 1600 ctrlSetTextColor [1, 1, 1, 1];
    (findDisplay 8099) displayCtrl 1601 ctrlSetTextColor [1, 1, 1, 1];
    (findDisplay 8099) displayCtrl 1602 ctrlSetTextColor [0, 0.8, 0, 1];
};

if (_ft isEqualTo 0) then {
    (findDisplay 8099) displayCtrl 1603 ctrlSetTextColor [0, 0.8, 0, 1];
    (findDisplay 8099) displayCtrl 1604 ctrlSetTextColor [1, 1, 1, 1];
    (findDisplay 8099) displayCtrl 1605 ctrlSetTextColor [1, 1, 1, 1];
};
if (_ft isEqualTo 1) then {
    (findDisplay 8099) displayCtrl 1603 ctrlSetTextColor [1, 1, 1, 1];
    (findDisplay 8099) displayCtrl 1604 ctrlSetTextColor [0, 0.8, 0, 1];
    (findDisplay 8099) displayCtrl 1605 ctrlSetTextColor [1, 1, 1, 1];
};
if (_ft isEqualTo 2) then {
    (findDisplay 8099) displayCtrl 1603 ctrlSetTextColor [1, 1, 1, 1];
    (findDisplay 8099) displayCtrl 1604 ctrlSetTextColor [1, 1, 1, 1];
    (findDisplay 8099) displayCtrl 1605 ctrlSetTextColor [0, 0.8, 0, 1];
};

if (_ftr isEqualTo 0) then {
    (findDisplay 8099) displayCtrl 1607 ctrlSetTextColor [0, 0.8, 0, 1];
    (findDisplay 8099) displayCtrl 1608 ctrlSetTextColor [1, 1, 1, 1];
    (findDisplay 8099) displayCtrl 1609 ctrlSetTextColor [1, 1, 1, 1];
};
if (_ftr isEqualTo 1) then {
    (findDisplay 8099) displayCtrl 1607 ctrlSetTextColor [1, 1, 1, 1];
    (findDisplay 8099) displayCtrl 1608 ctrlSetTextColor [0, 0.8, 0, 1];
    (findDisplay 8099) displayCtrl 1609 ctrlSetTextColor [1, 1, 1, 1];
};
if (_ftr isEqualTo 2) then {
    (findDisplay 8099) displayCtrl 1607 ctrlSetTextColor [1, 1, 1, 1];
    (findDisplay 8099) displayCtrl 1608 ctrlSetTextColor [1, 1, 1, 1];
    (findDisplay 8099) displayCtrl 1609 ctrlSetTextColor [0, 0.8, 0, 1];
};
