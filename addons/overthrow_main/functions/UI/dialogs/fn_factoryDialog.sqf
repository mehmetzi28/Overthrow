createDialog 'OT_dialog_factory';

private _cursel = lbCurSel 1500;
lbClear 1500;
private _done = [];
private _level = [] call OT_fnc_factoryLevel;

{
    if (isClass (configFile >> "CfgWeapons" >> _x)) then {
        _x = [_x] call BIS_fnc_baseWeapon;
        if (_x in _done) then { continue }; // base weapons may be duplicates
    };

    _done pushBack _x;

    (_x call OT_fnc_getClassDisplayInfo) params ["_pic", "_name"];

    private _needed = _x call OT_fnc_factoryItemLevel;
    private _locked = _needed > _level;
    if (_locked) then { _name = format ["%1 (level %2)", _name, _needed] };

    private _idx = lbAdd [1500, _name];
    if (_locked) then { lbSetColor [1500, _idx, [0.5, 0.5, 0.5, 1]] };
    lbSetPicture [1500, _idx, _pic];
    lbSetData [1500, _idx, _x];
} forEach (server getVariable ["GEURblueprints", []]);

if (_cursel >= count _done) then { _cursel = 0 };
lbSetCurSel [1500, _cursel];

[] call OT_fnc_factoryRefresh;
