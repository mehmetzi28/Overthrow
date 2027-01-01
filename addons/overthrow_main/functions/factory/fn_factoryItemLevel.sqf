/*
    Description:
    The level the factory needs to produce an item:
        1 - gear, static weapons and unarmed cars, trucks, boats and small drones
        2 - armed or armored vehicles on wheels, armed boats and transport aircraft
        3 - everything on tracks, artillery, attack helicopters and armed planes

    It only looks at the config, so that it also works for vehicles of other mods.

    Parameters:
        _this: STRING - Class of the item

    Usage: _cls call OT_fnc_factoryItemLevel;

    Returns: NUMBER
*/

private _cls = _this;
if (isNil "OT_factoryItemLevels") then { OT_factoryItemLevels = createHashMap };
private _known = OT_factoryItemLevels getOrDefault [_cls, 0];
if (_known > 0) exitWith { _known };

private _level = _cls call {
    private _cls = _this;
    if (_cls isKindOf "Bag_Base" || { !(_cls isKindOf "AllVehicles") } || { _cls isKindOf "StaticWeapon" }) exitWith { 1 };
    if (_cls isKindOf "Tank") exitWith { 3 };

    private _cfg = configFile >> "CfgVehicles" >> _cls;
    if (getNumber (_cfg >> "artilleryScanner") > 0) exitWith { 3 };

    // Weapons of the driver and of all turrets, also turrets on turrets
    private _weapons = getArray (_cfg >> "weapons");
    private _turrets = configProperties [_cfg >> "Turrets", "isClass _x", true];
    while { _turrets isNotEqualTo [] } do {
        private _turret = _turrets deleteAt 0;
        _weapons append getArray (_turret >> "weapons");
        _turrets append (configProperties [_turret >> "Turrets", "isClass _x", true]);
    };
    private _harmless = ["horn", "laserdesignator", "smokelauncher", "flarelauncher", "fakeweapon", "searchlight", "mastersafe"];
    _weapons = _weapons select {
        private _weapon = toLowerANSI _x;
        (_harmless findIf { _x in _weapon }) isEqualTo -1
            && { toLowerANSI getText (configFile >> "CfgWeapons" >> _weapon >> "simulation") isNotEqualTo "cmlauncher" }
    };
    private _armed = _weapons isNotEqualTo [];
    private _pylons = (configProperties [_cfg >> "Components" >> "TransportPylonsComponent" >> "Pylons", "isClass _x", true]) isNotEqualTo [];

    if (_cls isKindOf "Plane") exitWith { [2, 3] select (_armed || _pylons) };
    if (_cls isKindOf "Air") exitWith {
        // Door guns don't make a transport helicopter an attack helicopter
        if (_pylons || { _armed && { getNumber (_cfg >> "transportSoldier") < 4 } }) exitWith { 3 };
        [2, 1] select (!_armed && { getNumber (_cfg >> "isUav") isEqualTo 1 });
    };
    if (_armed) exitWith { 2 };
    private _armored = ["Wheeled_APC_F", "MRAP_01_base_F", "MRAP_02_base_F", "MRAP_03_base_F"];
    [1, 2] select ((_armored findIf { _cls isKindOf _x }) isNotEqualTo -1);
};

OT_factoryItemLevels set [_cls, _level];
_level;
