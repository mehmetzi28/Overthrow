disableSerialization;

private _display = findDisplay 8000;
private _speed = [] call OT_fnc_factorySpeed;
private _level = [] call OT_fnc_factoryLevel;

// Input, time and output of an item
private _recipeText = {
    params ["_cls", "_name", ["_spent", -1]];
    private _recipe = _cls call OT_fnc_factoryRecipe;
    if (_recipe isEqualTo []) exitWith { "" };
    _recipe params ["_minutes", "_batch", "_money", "_wood", "_steel", "_plastic"];

    private _input = [format ["$%1", [_money, 1, 0, true] call CBA_fnc_formatNumber]];
    if (_wood > 0) then { _input pushBack format ["%1 x wood", _wood] };
    if (_steel > 0) then { _input pushBack format ["%1 x steel", _steel] };
    if (_plastic > 0) then { _input pushBack format ["%1 x plastic", _plastic] };

    private _rate = _speed * OT_factoryProductionMulti;
    private _time = "no workers";
    if (_rate > 0) then {
        _time = format ["%1 mins", ceil (_minutes / _rate)];
        if (_spent >= 0) then {
            _time = format ["%1 of %2", floor (_spent / _rate), _time];
        };
    };
    format ["Input: %1<br/>Time: %2<br/>Output: %3 x %4", _input joinString " + ", _time, _batch, _name];
};

// What is being produced
private _currentCls = server getVariable ["GEURproducing", ""];
private _text = "<t size='0.8' align='center'>Factory is not currently producing anything. Add to the queue above or Reverse-Engineer nearby items to gain blueprints.</t>";
if (_currentCls != "") then {
    private _currentName = _currentCls call OT_fnc_getClassDisplayName;
    _text = format [
        "<t size='0.8' align='center'>Currently Producing</t><br/><t size='1.1' align='center'>%1</t><br/><t size='0.65' align='center'>%2</t>",
        _currentName,
        [_currentCls, _currentName, server getVariable ["GEURproducetime", 0]] call _recipeText
    ];
};
private _problem = spawner getVariable ["GEURproduceerror", ""];
if (_problem != "") then {
    _text = _text + format ["<br/><t size='0.65' align='center' color='#FF8C5A'>%1</t>", _problem];
};
(_display displayCtrl 1103) ctrlSetStructuredText parseText _text;

// Workers, level and supply
private _workers = server getVariable ["Factoryemploy", 2];
private _info = format [
    "Level %1 of 3 | Workers: %2 of 20 | Speed: %3%4 | Wages: $%5 /hr",
    _level,
    _workers,
    round (_speed * OT_factoryProductionMulti * 100),
    "%",
    _workers * ([] call OT_fnc_factoryWage)
];

private _upgrade = [] call OT_fnc_factoryUpgradeCost;
if (_upgrade isNotEqualTo []) then {
    _upgrade params ["_money", "_steel"];
    _info = _info + format [
        "<br/>Level %1: %2. Costs $%3 and %4 x steel",
        _level + 1,
        ["armed cars, light armor, transport aircraft", "tanks, artillery, attack aircraft"] select (_level - 1),
        [_money, 1, 0, true] call CBA_fnc_formatNumber,
        _steel
    ];
};

private _stock = ["OT_Wood", "OT_Steel", "OT_Plastic"] apply { [_x, OT_factoryPos] call OT_fnc_countInCargoContainers };
_info = _info + format ["<br/>In the containers: %1 x wood, %2 x steel, %3 x plastic", _stock select 0, _stock select 1, _stock select 2];

private _transit = server getVariable ["factoryTransit", []];
if (_transit isNotEqualTo []) then {
    private _list = _transit apply { format ["%1 x %2", _x select 1, (_x select 0) call OT_fnc_weaponGetName] };
    _info = _info + format ["<br/>Arriving at the next full hour: %1", _list joinString ", "];
};
(_display displayCtrl 1105) ctrlSetStructuredText parseText format ["<t size='0.65'>%1</t>", _info];

ctrlEnable [1609, _workers < 20];
ctrlEnable [1610, _workers > 0];
ctrlSetText [1611, ["Supply: Off", "Supply: On"] select (server getVariable ["factorySupply", true])];
if (_upgrade isEqualTo []) then {
    ctrlSetText [1612, "Highest level"];
    ctrlEnable [1612, false];
} else {
    ctrlSetText [1612, format ["Upgrade to level %1", _level + 1]];
};

// Queue
private _selected = lbCurSel 1501;
lbClear 1501;
private _queue = server getVariable ["factoryQueue", []];
{
    _x params ["_cls", "_qty"];
    private _idx = lbAdd [1501, format ["%1 x %2", _qty, _cls call OT_fnc_getClassDisplayName]];
    lbSetData [1501, _idx, _cls];
} forEach _queue;
if (_selected >= 0 && _queue isNotEqualTo []) then {
    lbSetCurSel [1501, _selected min ((count _queue) - 1)];
};

// Selected blueprint
private _index = lbCurSel 1500;
if (_index < 0) exitWith {};
private _cls = lbData [1500, _index];

([_cls, true] call OT_fnc_getClassDisplayInfo) params ["_pic", "_txt"];
ctrlSetText [1200, _pic];

private _needed = _cls call OT_fnc_factoryItemLevel;
private _locked = "";
if (_needed > _level) then {
    _locked = format ["<br/><t color='#FF8C5A'>Needs a level %1 factory</t>", _needed];
};
(_display displayCtrl 1100) ctrlSetStructuredText parseText format [
    "<t align='center' size='0.9'>%1</t><br/><t size='0.65' align='center'>%2%3</t>",
    _txt,
    [_cls, _txt] call _recipeText,
    _locked
];
