/*
    Description:
    Works out how a trade moves a town's prices, and optionally records it. Selling lowers what the town
    pays, down to 40%. Buying raises what it charges, up to 150%. Neither ever makes selling pay more or
    buying cost less than normal, so there is no profit in trading back and forth.

    Parameters:
        _town: STRING - Town name
        _cls: STRING - Class name of the item
        _qty: NUMBER - Number of items
        _selling: BOOL - True if a player is selling, false if buying
        _commit: BOOL - Record the trade (default: true)

    Usage: _total = _price * _qty * ([_town, _cls, _qty, true] call OT_fnc_marketTrade);

    Returns: NUMBER - Average price per item, relative to the current price
*/

params ["_town", "_cls", "_qty", "_selling", ["_commit", true]];

if (_qty < 1) exitWith { 1 };
if !(missionNamespace getVariable ["OT_dynamicMarket", false]) exitWith { 1 };
if !(_town in OT_allTowns) exitWith { 1 };

private _pressure = [_town, _cls] call OT_fnc_marketPressure;

// Bigger towns can absorb more goods
private _population = server getVariable [format ["population%1", _town], 500];
private _basePrice = 1 max ((cost getVariable [_cls, [10, 0, 0, 0]]) select 0);
private _step = 1 min (_basePrice / (2000 max (_population * 20)));
if !(_selling) then { _step = -_step };

private _factor = {
    if (_selling) then { 1 - (0.6 * (0 max _this)) } else { 1 - (0.5 * (0 min _this)) };
};

private _first = _pressure call _factor;
private _sum = 0;
for "_i" from 1 to _qty do {
    _sum = _sum + (_pressure call _factor);
    _pressure = -1 max (_pressure + _step) min 1;
};

if (_commit) then {
    private _now = (((date select 0) - 2035) + dateToNumber date) * 8760;
    private _var = format ["market%1", _town];

    // Items that are back to normal don't need to be remembered
    private _market = (server getVariable [_var, []]) select {
        (_x select 0) isNotEqualTo _cls && { abs ([_town, _x select 0] call OT_fnc_marketPressure) > 0.01 };
    };
    _market pushBack [_cls, _pressure, _now];
    server setVariable [_var, _market, true];
};

_sum / (_qty * _first);
