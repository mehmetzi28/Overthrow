/*
    Description:
    Fills the garrison window with a list of the soldiers and guns stationed here.

    Usage: call OT_fnc_garrisonOverview;
*/

disableSerialization;

private _display = findDisplay 9000;
if (isNull _display) exitWith {};

// Same choice of base as OT_fnc_addGarrison
private _pos = getPos player;
private _code = "";
private _base = _pos call OT_fnc_nearestBase;
if (!isNil "_base" && { (_base select 0) distance _pos <= 250 }) then {
    _code = format ["fob%1", _base select 0];
} else {
    private _objective = _pos call OT_fnc_nearestObjective;
    if (!isNil "_objective" && { (_objective select 0) distance _pos <= 250 }) then { _code = _objective select 1 };
};

private _group = spawner getVariable [format ["resgarrison%1", _code], grpNull];
private _names = ((units _group) select { alive _x }) apply {
    private _vehicle = objectParent _x;
    if (_vehicle isKindOf "StaticWeapon") then {
        (typeOf _vehicle) call OT_fnc_vehicleGetName;
    } else {
        (typeOf _x) call OT_fnc_vehicleGetName;
    };
};

private _text = format ["<t size='1.1' align='center'>Garrison: %1</t><br/>", count _names];
if (_names isEqualTo []) then {
    _text = _text + "<t size='0.9' align='center'>Nobody is stationed here</t>";
} else {
    private _types = _names arrayIntersect _names;
    _types sort true;
    {
        private _type = _x;
        _text = _text + format ["<t size='0.9'>%1 x %2</t><br/>", { _x isEqualTo _type } count _names, _type];
    } forEach _types;
};

(_display displayCtrl 1101) ctrlSetStructuredText parseText _text;
