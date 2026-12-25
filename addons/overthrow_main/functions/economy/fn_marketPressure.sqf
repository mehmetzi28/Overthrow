/*
    Description:
    How far a town's market is from normal for one item. Players push it by buying and selling, and it
    recovers over 12 in-game hours. Always 0 when the "Town Markets" setting is off.

    Parameters:
        _town: STRING - Town name
        _cls: STRING - Class name of the item

    Usage: [_town, _cls] call OT_fnc_marketPressure;

    Returns: NUMBER - From -1 (sold out) to 1 (flooded)
*/

params ["_town", "_cls"];

if !(missionNamespace getVariable ["OT_dynamicMarket", false]) exitWith { 0 };
if !(_town in OT_allTowns) exitWith { 0 };

private _market = server getVariable [format ["market%1", _town], []];
private _index = _market findIf { (_x select 0) isEqualTo _cls };
if (_index isEqualTo -1) exitWith { 0 };

(_market select _index) params ["", "_pressure", "_updated"];

// Hours since 2035, small enough to keep its precision
private _now = (((date select 0) - 2035) + dateToNumber date) * 8760;
private _recovered = (0 max (_now - _updated)) / 12;

if (_pressure > 0) then {
    0 max (_pressure - _recovered);
} else {
    0 min (_pressure + _recovered);
};
