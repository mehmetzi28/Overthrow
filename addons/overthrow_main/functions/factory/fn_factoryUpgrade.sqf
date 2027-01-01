/*
    Description:
    Buys the next level of the factory, from the factory screen. The steel has to be in the
    containers at the factory.

    Usage: [] call OT_fnc_factoryUpgrade;

    Returns: Nothing
*/

private _price = [] call OT_fnc_factoryUpgradeCost;
if (_price isEqualTo []) exitWith {};
_price params ["_money", "_steel"];

if !(call OT_fnc_playerIsGeneral) exitWith {
    "Only generals can upgrade the factory" call OT_fnc_notifyMinor;
};
if (([] call OT_fnc_resistanceFunds) < _money) exitWith {
    "The resistance cannot afford this" call OT_fnc_notifyMinor;
};
if !(["OT_Steel", _steel, OT_factoryPos] call OT_fnc_takeFromCargoContainers) exitWith {
    format ["The upgrade needs %1 x steel in the containers at the factory", _steel] call OT_fnc_notifyMinor;
};

[-_money] call OT_fnc_resistanceFunds;
private _level = ([] call OT_fnc_factoryLevel) + 1;
server setVariable ["factoryLevel", _level, true];
[_level] remoteExec ["OT_fnc_factoryProps", 2];
format ["The factory is now level %1", _level] remoteExec ["OT_fnc_notifyGood", 0, false];

closeDialog 0;
[] call OT_fnc_factoryDialog;
