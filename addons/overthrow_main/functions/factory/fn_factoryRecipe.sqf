/*
    Description:
    What the factory needs to produce one batch of an item. The factory and its screen both use this,
    so that the screen shows what is really charged.

    Parameters:
        _this: STRING - Class of the item

    Usage: _cls call OT_fnc_factoryRecipe;

    Returns: ARRAY - [minutes at normal speed, items per batch, money, wood, steel, plastic], or an
    empty array if the item has no price
*/

private _cost = cost getVariable [_this, []];
if (_cost isEqualTo []) exitWith { [] };
_cost params ["_base", ["_wood", 0], ["_steel", 0], ["_plastic", 0]];

private _minutes = 1;
if (_base > 240) then { _minutes = 10 };
if (_base > 10000) then { _minutes = 20 };
if (_base > 20000) then { _minutes = 30 };
if (_base > 50000) then { _minutes = 60 };
_minutes = _minutes + (round (_wood + 1)) + (round (_steel * 0.2)) + (round (_plastic * 5));
_minutes = (_minutes max 5) min 120;

// Small items need less than one piece of a material, so several are made of one piece
private _batch = 1;
{
    if (_x > 0 && _x < 1) then { _batch = round (1 / _x) };
} forEach [_wood, _steel, _plastic];

[_minutes, _batch, round (_base * _batch * 0.6), ceil _wood, ceil _steel, ceil _plastic];
