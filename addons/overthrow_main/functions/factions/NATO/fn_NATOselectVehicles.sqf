/*
	Description:
	Replaces the map's default NATO vehicles, static weapons and specialists with ones
	from the chosen occupying faction. Anything the faction doesn't have
	keeps the map default, so every NATO operation still has something to use.

	Must run on the server, after initVar.sqf and before OT_fnc_initNATO.

	Parameters:
		_this # 0: STRING - Faction class name

	Usage: ["rhs_faction_usarmy_d"] call OT_fnc_NATOselectVehicles;
*/

params [["_faction", "", [""]]];

private _cfgVehicles = configFile >> "CfgVehicles";
private _cfgWeapons = configFile >> "CfgWeapons";

private _allTurretConfigs = {
    // Returns the config of every turret below _this, including nested ones
    private _found = [];
    {
        _found pushBack _x;
        _found append (_x call _allTurretConfigs);
    } forEach ("true" configClasses (_this >> "Turrets"));
    _found;
};

private _isRealWeapon = {
    private _name = toLowerANSI _this;
    if ("smoke" in _name || "flare" in _name || "horn" in _name || "laser" in _name || "fake" in _name) exitWith { false };
    if (_this isKindOf ["SmokeLauncher", _cfgWeapons]) exitWith { false };
    (["MGunCore", "CannonCore", "LauncherCore"] findIf { _name isKindOf [_x, _cfgWeapons] }) != -1;
};

private _hmgs = [];
private _gmgs = [];
private _staticATs = [];
private _staticAAs = [];
private _mortars = [];
private _trucks = [];
private _cars = [];
private _armedCars = [];
private _apcs = [];
private _tanks = [];
private _attackHelis = [];
private _transportHelis = [];
private _smallHelis = [];
private _jets = [];
private _boats = [];
private _snipers = [];
private _spotters = [];
private _aaSpecs = [];
private _aaAssistants = [];
private _officers = [];

private _lowerFaction = toLowerANSI _faction;

// Factions whose vehicles are used alongside the chosen one
private _factions = [_faction];
// RHS keeps US jets in a separate air force faction
if ("rhs_faction_us" in _lowerFaction || "rhs_faction_socom" in _lowerFaction) then { _factions pushBackUnique "rhs_faction_usaf" };
// and some armies split into a ground and an air faction
if ("ground" in _lowerFaction) then { _factions pushBackUnique (_lowerFaction regexReplace ["ground", "air"]) };

// Factions that only fill in for what those don't have
private _fillInFactions = [];
if ("rhs_faction_usmc" in _lowerFaction) then { _fillInFactions pushBack (_lowerFaction regexReplace ["usmc", "usarmy"]) };
if ("rhs_faction_socom" in _lowerFaction) then { _fillInFactions pushBack "rhs_faction_usarmy_d" };

// Class name parts that mark support vehicles, for mods that leave out the config values
private _supportNames = ["reammo", "refuel", "repair", "recovery", "_fuel", "_ammo", "_amb", "medical", "medevac", "_med_"];

private _scanFaction = {
    params ["_currentFaction"];
    {
        private _cls = configName _x;
        private _name = toLowerANSI _cls;

        if (_cls isKindOf "CAManBase") then {
            // Infantry only comes from the chosen faction itself
            if (_currentFaction isNotEqualTo _faction) then { continue };
            // 3CB shortens these to SNI, SPOT, OFF and AA_ASST
            private _parts = _name splitString "_";
            if ("sniper" in _name || "sni" in _parts) then { _snipers pushBack _cls };
            if ("spotter" in _name || "spot" in _parts) then { _spotters pushBack _cls };
            if ("officer" in _name || "off" in _parts) then { _officers pushBack _cls };
            if ("aaa" in _parts || { "aa" in _parts && { "asst" in _parts } }) then {
                _aaAssistants pushBack _cls;
            } else {
                if ("aa" in _parts) then { _aaSpecs pushBack _cls };
            };
            continue;
        };

        // Drones keep the map default, and support vehicles aren't useful in combat
        if (getNumber (_x >> "isUav") > 0) then { continue };
        if (getNumber (_x >> "transportFuel") > 0
            || { getNumber (_x >> "transportRepair") > 0 }
            || { getNumber (_x >> "transportAmmo") > 0 }
            || { getNumber (_x >> "attendant") > 0 }
            || { _supportNames findIf { _x in _name } != -1 }
        ) then { continue };

        private _turrets = _x call _allTurretConfigs;

        if (_cls isKindOf "StaticWeapon") then {
            if (_cls isKindOf "StaticMortar" || "mortar" in _name) then { _mortars pushBack _cls; continue };
            if (getNumber (_x >> "artilleryScanner") > 0) then { continue };
            // RHS and 3CB don't always use the vanilla base classes, so go by the name first
            if (["stinger", "igla", "rbs70", "zu23"] findIf { _x in _name } != -1) then { _staticAAs pushBack _cls; continue };
            if (["tow_", "milan", "kornet", "metis", "spg9"] findIf { _x in _name } != -1) then { _staticATs pushBack _cls; continue };
            if (_cls isKindOf "StaticAAWeapon" || "static_aa" in _name) then { _staticAAs pushBack _cls; continue };
            if (_cls isKindOf "StaticATWeapon" || "static_at" in _name) then { _staticATs pushBack _cls; continue };
            if (_cls isKindOf "StaticGrenadeLauncher" || "gmg" in _name || "mk19" in _name || "ags30" in _name) then { _gmgs pushBack _cls; continue };
            if (_cls isKindOf "StaticMGWeapon") then { _hmgs pushBack _cls };
            continue;
        };

        private _seats = getNumber (_x >> "transportSoldier") + ({ getNumber (_x >> "showAsCargo") > 0 } count _turrets);
        private _weapons = getArray (_x >> "weapons");
        { _weapons append getArray (_x >> "weapons") } forEach _turrets;
        private _armed = (_weapons findIf { _x call _isRealWeapon }) != -1;
        if (_cls isKindOf "Air" && { !_armed }) then {
            _armed = ("true" configClasses (_x >> "Components" >> "TransportPylonsComponent" >> "Pylons")) isNotEqualTo [];
        };

        if (_cls isKindOf "Helicopter") then {
            if (_seats >= 6) then { _transportHelis pushBack [_seats, _cls]; continue };
            if (_armed) then { _attackHelis pushBack _cls } else { _smallHelis pushBack _cls };
            continue;
        };
        if (_cls isKindOf "Plane") then {
            if (_armed && { _seats < 3 }) then { _jets pushBack _cls };
            continue;
        };
        if (_cls isKindOf "Ship") then {
            if (_armed) then { _boats pushBack _cls };
            continue;
        };
        if (_cls isKindOf "Tank") then {
            if (!_armed || { getNumber (_x >> "artilleryScanner") > 0 }) then { continue };
            if (_seats >= 4) then { _apcs pushBack _cls; continue };
            // Self-propelled anti-air guns can't fill in for a tank
            if !("zsu" in _name) then { _tanks pushBack _cls };
            continue;
        };
        if (_cls isKindOf "Wheeled_APC_F") then {
            if (_armed) then { _apcs pushBack _cls };
            continue;
        };
        if (_cls isKindOf "Truck_F") then {
            if (getNumber (_x >> "artilleryScanner") > 0) then { continue };
            // RHS builds its MRAPs on the truck class
            if (_armed) then { _armedCars pushBack _cls; continue };
            if (_seats >= 8) then { _trucks pushBack _cls };
            continue;
        };
        if (_cls isKindOf "Car" && { !(_cls isKindOf "Quadbike_01_base_F") }) then {
            if (getNumber (_x >> "artilleryScanner") > 0) then { continue };
            if (_armed) then { _armedCars pushBack _cls } else { _cars pushBack [_seats, _cls] };
        };
    } forEach (format ["(getNumber (_x >> 'scope') == 2) && { getNumber (_x >> 'side') == 1 } && { getText (_x >> 'faction') == '%1' }", _currentFaction] configClasses _cfgVehicles);
};

{ [_x] call _scanFaction } forEach _factions;

if (_fillInFactions isNotEqualTo []) then {
    private _lists = [
        _hmgs, _gmgs, _staticATs, _staticAAs, _mortars, _trucks, _cars, _armedCars, _apcs, _tanks,
        _attackHelis, _transportHelis, _smallHelis, _jets, _boats
    ];
    private _counts = _lists apply { count _x };
    { [_x] call _scanFaction } forEach _fillInFactions;
    // Undo the additions to everything the faction already had
    {
        private _count = _counts # _forEachIndex;
        if (_count > 0) then { _x resize _count };
    } forEach _lists;
};

// Low tripods can't shoot over the sandbags and railings NATO puts these behind
private _isTall = { !("mini" in toLowerANSI _this) && { !("_low" in toLowerANSI _this) } };
private _tallHmgs = _hmgs select { _x call _isTall };
if (_tallHmgs isNotEqualTo []) then { _hmgs = _tallHmgs };
// The vanilla static guns only have "high" in the name of the tall variant
private _highHmgs = _hmgs select { "_high_" in toLowerANSI _x };
if (_highHmgs isNotEqualTo []) then { _hmgs = _highHmgs };
private _highGmgs = _gmgs select { "_high_" in toLowerANSI _x };
if (_highGmgs isNotEqualTo []) then { _gmgs = _highGmgs };

// Specialists
if (_snipers isNotEqualTo []) then {
    OT_NATO_Unit_Sniper = selectRandom _snipers;
    if (_spotters isEqualTo []) then { _spotters = _snipers };
};
if (_spotters isNotEqualTo []) then { OT_NATO_Unit_Spotter = selectRandom _spotters };
if (_aaSpecs isNotEqualTo []) then {
    OT_NATO_Unit_AA_spec = selectRandom _aaSpecs;
    if (_aaAssistants isEqualTo []) then { _aaAssistants = _aaSpecs };
};
if (_aaAssistants isNotEqualTo []) then { OT_NATO_Unit_AA_ass = selectRandom _aaAssistants };
if (_officers isNotEqualTo []) then { OT_NATO_Unit_HVT = selectRandom _officers };

// Ground vehicles
if (_armedCars isEqualTo []) then { _armedCars = _apcs };
if (_apcs isEqualTo []) then { _apcs = _armedCars };
if (_tanks isEqualTo []) then { _tanks = _apcs };

if (_trucks isNotEqualTo []) then { OT_NATO_Vehicle_Transport = _trucks };
if (_cars isNotEqualTo []) then {
    OT_NATO_Vehicle_HVT = (selectRandom _cars) # 1;
    private _roomyCars = _cars select { _x # 0 >= 3 };
    if (_roomyCars isNotEqualTo []) then { OT_NATO_Vehicle_Transport_Light = (selectRandom _roomyCars) # 1 };
};
if (_armedCars isNotEqualTo []) then {
    OT_NATO_Vehicles_GroundSupport = _armedCars;
    OT_NATO_Vehicles_Convoy = _armedCars;
    OT_NATO_Vehicles_PoliceSupport = _armedCars;
};
if (_apcs isNotEqualTo []) then { OT_NATO_Vehicles_APC = _apcs };
if (_tanks isNotEqualTo []) then { OT_NATO_Vehicles_TankSupport = _tanks };
if (_boats isNotEqualTo []) then { OT_NATO_Vehicle_Boat_Small = selectRandom _boats };

// Aircraft
if (_attackHelis isNotEqualTo []) then {
    OT_NATO_Vehicles_AirSupport = _attackHelis;
    OT_NATO_Vehicles_AirSupport_Small = _attackHelis;
};
if (_transportHelis isNotEqualTo []) then {
    _transportHelis sort true; // Fewest seats first
    private _classes = _transportHelis apply { _x # 1 };
    OT_NATO_Vehicle_AirTransport = _classes;
    OT_NATO_Vehicle_AirTransport_Small = _classes # 0;
    OT_NATO_Vehicle_AirTransport_Large = _classes # -1;
    OT_NATO_Vehicle_CTRGTransport = selectRandom _classes;
    if (_smallHelis isEqualTo []) then { _smallHelis = [_classes # 0] };
};
if (_smallHelis isNotEqualTo []) then { OT_NATO_Vehicle_PoliceHeli = selectRandom _smallHelis };
if (_transportHelis isNotEqualTo [] || { _attackHelis isNotEqualTo [] }) then {
    private _garrison = [];
    for "_i" from 1 to 2 do {
        if (_attackHelis isNotEqualTo []) then { _garrison pushBack [selectRandom _attackHelis, 1] };
    };
    for "_i" from 1 to 3 do {
        if (_transportHelis isNotEqualTo []) then { _garrison pushBack [(selectRandom _transportHelis) # 1, 2] };
    };
    OT_NATO_Vehicles_AirGarrison = _garrison;
};
if (_jets isNotEqualTo []) then {
    OT_NATO_Vehicles_AirWingedSupport = _jets;
    OT_NATO_Vehicles_JetGarrison = [[selectRandom _jets, 1], [selectRandom _jets, 1]];
};

// Static weapons and base garrisons
if (_mortars isNotEqualTo []) then { OT_NATO_Mortar = selectRandom _mortars };
if (_staticAAs isNotEqualTo []) then {
    private _aa = selectRandom _staticAAs;
    OT_NATO_Vehicles_StaticAAGarrison = [_aa, _aa];
};
if (_hmgs isNotEqualTo []) then {
    private _hmg = selectRandom _hmgs;
    private _gmg = if (_gmgs isEqualTo []) then { _hmg } else { selectRandom _gmgs };
    private _at = if (_staticATs isEqualTo []) then { _gmg } else { selectRandom _staticATs };
    private _aa = if (_staticAAs isEqualTo []) then { _hmg } else { selectRandom _staticAAs };

    OT_NATO_HMG = _hmg;
    OT_NATO_StaticGarrison_LevelOne = [_hmg];
    OT_NATO_StaticGarrison_LevelTwo = [_hmg, _hmg, _gmg, selectRandom OT_NATO_Vehicles_GroundSupport];
    OT_NATO_StaticGarrison_LevelThree = [_at, _aa, _hmg, _hmg, _gmg, selectRandom OT_NATO_Vehicles_GroundSupport, selectRandom OT_NATO_Vehicles_GroundSupport];

    private _armour = selectRandom OT_NATO_Vehicles_APC;
    OT_NATO_Vehicles_HQGarrison = [_armour, _armour, _gmg, _gmg, _gmg, _hmg, _hmg, _hmg];
};

diag_log format [
    "Overthrow: Vehicles for %1: %2 trucks, %3 cars, %4 armed cars, %5 APCs, %6 tanks, %7 attack helis, %8 transport helis, %9 jets, %10 static MGs",
    _faction,
    count _trucks,
    count _cars,
    count _armedCars,
    count _apcs,
    count _tanks,
    count _attackHelis,
    count _transportHelis,
    count _jets,
    count _hmgs
];
