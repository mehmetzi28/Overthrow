/*
    Description:
    Whether an item in the buy dialog can be bought several at a time. Vehicles, soldiers and weapons
    are bought one by one, and so is anything the player would have to wear.

    Parameters:
        _this: STRING - Class name

    Usage: _cls call OT_fnc_canBuyMultiple;

    Returns: BOOL
*/

private _cls = _this;
private _cfgWeapons = configFile >> "CfgWeapons";

if (_cls in ["", "Set_HMG", "V_RebreatherIA", OT_item_UAV]) exitWith { false };
if (_cls in OT_allSquads || { _cls in OT_allStaticBackpacks }) exitWith { false };
if (_cls isKindOf "AllVehicles") exitWith { false };
if (["Launcher", "Rifle", "Pistol"] findIf { _cls isKindOf [_x, _cfgWeapons] } != -1) exitWith { false };
if (_cls isKindOf "Bag_Base" || { _cls in OT_allClothing }) exitWith {
    (player getVariable ["OT_shopTarget", "Self"]) isEqualTo "Vehicle";
};

true;
