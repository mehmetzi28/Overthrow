/*
    Description:
    One minute of work at the factory. Takes the next item from the queue, pays for it and puts it in
    the container or on the road when it's done. Called by the resistance loop on the server.

    Usage: [] call OT_fnc_factoryUpdate;

    Returns: Nothing
*/

if !("Factory" in (server getVariable ["GEURowned", []])) exitWith {};

private _queue = server getVariable ["factoryQueue", []];
private _next = (_queue param [0, ["", 0]]) select 0;
private _current = server getVariable ["GEURproducing", ""];
private _spent = server getVariable ["GEURproducetime", 0];

// What is already paid for is finished, even if it was removed from the queue
if (_current isNotEqualTo _next && { _spent <= 0 || _current isEqualTo "" }) then {
    _current = _next;
    _spent = 0;
    server setVariable ["GEURproducing", _current, true];
    server setVariable ["GEURproducetime", 0, true];
};
if (_current isEqualTo "") exitWith { [""] call OT_fnc_factoryProblem };

private _removeFromQueue = {
    if (_next isNotEqualTo _current) exitWith {};
    private _item = _queue select 0;
    if (_item select 1 > 1) then {
        _item set [1, (_item select 1) - 1];
    } else {
        _queue deleteAt 0;
    };
    server setVariable ["factoryQueue", _queue, true];
};

private _recipe = _current call OT_fnc_factoryRecipe;
if (_recipe isEqualTo []) exitWith {
    [format ["Factory can't produce %1, it was removed from the queue", _current call OT_fnc_getClassDisplayName]] call OT_fnc_factoryProblem;
    if (_next isEqualTo _current) then {
        _queue deleteAt 0;
        server setVariable ["factoryQueue", _queue, true];
    };
    server setVariable ["GEURproducing", "", true];
    server setVariable ["GEURproducetime", 0, true];
};
_recipe params ["_minutes", "_batch", "_money", "_wood", "_steel", "_plastic"];

private _speed = ([] call OT_fnc_factorySpeed) * OT_factoryProductionMulti;
if (_speed <= 0) exitWith { ["Factory has no workers"] call OT_fnc_factoryProblem };
if !(server getVariable ["factoryPaid", true]) exitWith {
    ["Factory workers are on strike until the resistance can pay their wages"] call OT_fnc_factoryProblem;
};

if (_spent <= 0) then {
    private _materials = [["OT_Wood", _wood, "wood"], ["OT_Steel", _steel, "steel"], ["OT_Plastic", _plastic, "plastic"]];
    private _need = [];
    {
        _x params ["_cls", "_amount", "_name"];
        if !([_cls, _amount, OT_factoryPos] call OT_fnc_hasFromCargoContainers) then {
            _need pushBack format ["%1 x %2", _amount, _name];
        };
    } forEach _materials;
    if (([] call OT_fnc_resistanceFunds) < _money) then {
        _need pushBack format ["$%1 resistance funds", [_money, 1, 0, true] call CBA_fnc_formatNumber];
    };
    if (_need isNotEqualTo []) exitWith {
        [format ["Factory has insufficient resources to produce %1 (need: %2)", _current call OT_fnc_getClassDisplayName, _need joinString ", "]] call OT_fnc_factoryProblem;
    };

    {
        _x params ["_cls", "_amount"];
        [_cls, _amount, OT_factoryPos] call OT_fnc_takeFromCargoContainers;
    } forEach _materials;
    [-_money] call OT_fnc_resistanceFunds;
    _spent = _speed;
} else {
    _spent = _spent + _speed;
};
if (_spent <= 0) exitWith {};

if (_spent < _minutes) exitWith {
    server setVariable ["GEURproducetime", _spent, true];
    [""] call OT_fnc_factoryProblem;
};

// It's already paid for, so if there is no room it waits here and tries again next time
private _problem = "";
if (!(_current isKindOf "Bag_Base") && _current isKindOf "AllVehicles") then {
    private _name = _current call OT_fnc_vehicleGetName;
    private _pos = OT_factoryVehicleSpawn findEmptyPosition [5, 100, _current];
    // There is rarely room for a boat on land, a spot that fits a truck will do
    if (_pos isEqualTo [] && { _current isKindOf "Ship" }) then {
        _pos = OT_factoryVehicleSpawn findEmptyPosition [5, 100, "B_Truck_01_transport_F"];
    };
    if (_pos isEqualTo []) exitWith {
        _problem = format ["Factory has no room to produce %1, please clear the road", _name];
    };
    private _veh = _current createVehicle _pos;
    // Save this vehicle even if it is unowned (somebody requested it, so they'll come back and claim it... eventually)
    _veh setVariable ["OT_forceSaveUnowned", true, true];
    clearWeaponCargoGlobal _veh;
    clearMagazineCargoGlobal _veh;
    clearBackpackCargoGlobal _veh;
    clearItemCargoGlobal _veh;
    _veh setDir OT_factoryVehicleDir;
    format ["Factory has produced %1 x %2", _batch, _name] remoteExec ["OT_fnc_notifyMinor", 0, false];
} else {
    private _container = [] call OT_fnc_factoryContainer;
    if (isNull _container) exitWith {
        _problem = "Factory has no room to place container, please clear marker area";
    };
    if (_current isKindOf "Bag_Base") exitWith {
        _container addBackpackCargoGlobal [_current call BIS_fnc_basicBackpack, _batch];
    };
    private _cfgWeapons = configFile >> "CfgWeapons";
    if ((["Rifle", "Launcher", "Pistol"] findIf { _current isKindOf [_x, _cfgWeapons] }) isNotEqualTo -1) exitWith {
        _container addWeaponCargoGlobal [_current, _batch];
    };
    if (_current isKindOf ["Default", configFile >> "CfgMagazines"]) exitWith {
        _container addMagazineCargoGlobal [_current, _batch];
    };
    _container addItemCargoGlobal [_current, _batch];
};

// Something that has no room and was removed from the queue would block the factory forever
if (_problem isNotEqualTo "" && { _next isNotEqualTo _current }) exitWith {
    [_money] call OT_fnc_resistanceFunds;
    format ["Factory has given up on %1, the money was returned", _current call OT_fnc_getClassDisplayName] remoteExec ["OT_fnc_notifyMinor", 0, false];
    [""] call OT_fnc_factoryProblem;
    server setVariable ["GEURproducing", "", true];
    server setVariable ["GEURproducetime", 0, true];
};

[_problem] call OT_fnc_factoryProblem;
if (_problem isNotEqualTo "") exitWith {
    server setVariable ["GEURproducetime", _minutes, true];
};

call _removeFromQueue;
server setVariable ["GEURproducing", "", true];
server setVariable ["GEURproducetime", 0, true];
