/*
    Description:
    Buys the item selected in the buy or recruit dialog.

    Parameters:
        _qty: NUMBER - How many to buy, -1 for as many as the player can afford and carry (default: 1)

    Usage: [10] call OT_fnc_buy;
*/

params [["_qty", 1, [0]]];

private _idx = lbCurSel 1500;
private _cls = lbData [1500, _idx];

private _price = lbValue [1500, _idx];
if (_price isEqualTo -1) exitWith {};
if (_qty isNotEqualTo 1 && { !(_cls call OT_fnc_canBuyMultiple) }) then { _qty = 1 };

private _chems = server getVariable ["reschems", 0];
private _cost = cost getVariable [_cls, [0, 0, 0, 0]];
if (_cls in OT_allExplosives && _chems < (_cost select 3)) exitWith { format ["You need %1 chemicals", _cost select 3] call OT_fnc_notifyMinor };

private _money = player getVariable "money";
if (_money < _price) exitWith { "You cannot afford that!" call OT_fnc_notifyMinor };

//If faction dealer, increase standing
private _addStanding = {
    params ["_count"];
    private _civ = OT_interactingWith;
    if (!isNil "_civ" && { _civ getVariable ["factionrep", false] } && { !((_cls isKindOf "Land") || (_cls isKindOf "Air") || (_cls isKindOf "Ship")) }) then {
        private _faction = _civ getVariable ["faction", ""];
        if (_faction isNotEqualTo "") then {
            private _increase = (floor (_price / 1000)) * _count;
            if (_increase > 0) then {
                private _factionName = server getVariable format ["factionname%1", _faction];
                server setVariable [format ["standing%1", _faction], (server getVariable [format ["standing%1", _faction], 0]) + _increase, true];
                format ["+%1 %2", _increase, _factionName] call OT_fnc_notifyMinor;
            };
        };
    };
};

// Prices in a town shop can move with every item bought, see OT_fnc_marketTrade
private _display = findDisplay 8000;
(_display getVariable ["OT_shop", ["", 0, 1]]) params ["_shopTown", "_shopStanding", "_shopMultiplier"];
private _getTotal = {
    params ["_count"];
    round (_price * _count * ([_shopTown, _cls, _count, false, false] call OT_fnc_marketTrade));
};
private _pay = {
    params ["_count"];
    [-([_count] call _getTotal)] call OT_fnc_money;
    [_count] call _addStanding;

    if (_shopTown in OT_allTowns) then {
        [_shopTown, _cls, _count, false] call OT_fnc_marketTrade;
        lbSetValue [1500, _idx, ([_shopTown, _cls, _shopStanding] call OT_fnc_getPrice) * _shopMultiplier];
        [_display displayCtrl 1500, _idx] call OT_fnc_displayShopPic;
    };
};

if (_cls == "Set_HMG") exitWith {
    private _pos = (getPosATL player) findEmptyPosition [5, 100, "C_Quadbike_01_F"];
    if (_pos isEqualTo []) exitWith { "Not enough space, please clear an area nearby" call OT_fnc_notifyMinor };

    [-_price] call OT_fnc_money;
    private _veh = "C_Quadbike_01_F" createVehicle _pos;
    [_veh, getPlayerUID player] call OT_fnc_setOwner;
    clearWeaponCargoGlobal _veh;
    clearMagazineCargoGlobal _veh;
    clearBackpackCargoGlobal _veh;
    clearItemCargoGlobal _veh;
    _veh addBackpackCargoGlobal ["I_HMG_01_high_weapon_F", 1];
    _veh addBackpackCargoGlobal ["I_HMG_01_support_high_F", 1];

    player reveal _veh;
    format ["You bought a Quad Bike w/ HMG for $%1", _price] call OT_fnc_notifyMinor;
    playSound "3DEN_notificationDefault";
};
if (OT_interactingWith getVariable ["factionrep", false] && ((_cls isKindOf "Land") || (_cls isKindOf "Air") || (_cls isKindOf "Ship"))) exitWith {
    private _blueprints = server getVariable ["GEURblueprints", []];
    if !(_cls in _blueprints) then {
        _blueprints pushBack _cls;
        [-_price] call OT_fnc_money;
        server setVariable ["GEURblueprints", _blueprints, true];
        private _factionName = OT_interactingWith getVariable ["factionrepname", ""];
        format ["%1 has bought %2 blueprint from %3", name player, _cls call OT_fnc_vehicleGetName, _factionName] remoteExec ["OT_fnc_notifyMinor", 0, false];
        closeDialog 0;
    };
};
if (_cls isKindOf "CAManBase") exitWith {
    [_cls, getPosATL player, group player] call OT_fnc_recruitSoldier;
};
if (_cls in OT_allSquads) exitWith {
    [_cls, getPosATL player] call OT_fnc_recruitSquad;
};
if (_cls == OT_item_UAV) exitWith {
    private _pos = (getPosATL player) findEmptyPosition [5, 100, _cls];
    if (_pos isEqualTo []) exitWith { "Not enough space, please clear an area nearby" call OT_fnc_notifyMinor };

    [-_price] call OT_fnc_money;

    private _veh = createVehicle [_cls, _pos, [], 0, ""];
    _veh setVariable ["OT_spawntrack", true, true]; //Tells virtualization to track this vehicle like it's a player.
    createVehicleCrew _veh;
    {
        [_x, getPlayerUID player] call OT_fnc_setOwner;
    } forEach (crew _veh);

    [_veh, getPlayerUID player] call OT_fnc_setOwner;

    if ("ItemGPS" in (assignedItems player)) then {
        player addItem OT_item_UAVterminal;
    } else {
        if !(OT_item_UAVterminal in (assignedItems player)) then {
            player linkItem OT_item_UAVterminal;
        };
    };

    player connectTerminalToUAV _veh;

    player reveal _veh;
    format ["You bought a Quadcopter"] call OT_fnc_notifyMinor;
    playSound "3DEN_notificationDefault";
    hint "To use a UAV, scroll your mouse wheel to 'Open UAV Terminal' then right click your green quadcopter on the ground and 'Connect terminal to UAV'";
};
if (_cls in OT_allVehicles) exitWith {
    private _pos = (getPosATL player) findEmptyPosition [5, 100, _cls];
    if (_pos isEqualTo []) exitWith { "Not enough space, please clear an area nearby" call OT_fnc_notifyMinor };

    [-_price] call OT_fnc_money;
    private _veh = _cls createVehicle _pos;
    [_veh, getPlayerUID player] call OT_fnc_setOwner;
    clearWeaponCargoGlobal _veh;
    clearMagazineCargoGlobal _veh;
    clearBackpackCargoGlobal _veh;
    clearItemCargoGlobal _veh;

    if (_cls == OT_vehType_service) then {
        _veh addItemCargoGlobal ["ToolKit", 1];
        [_veh, 3, "ACE_Wheel"] call ace_repair_fnc_addSpareParts;
    };

    player reveal _veh;
    format ["You bought a %1 for $%2", _cls call OT_fnc_vehicleGetName, _price] call OT_fnc_notifyMinor;
    playSound "3DEN_notificationDefault";
};
if (_cls isKindOf "Ship") exitWith {
    private _pos = (getPosATL player) findEmptyPosition [5, 100, _cls];
    if (_pos isEqualTo []) exitWith { "Not enough space, please clear an area nearby" call OT_fnc_notifyMinor };

    [-_price] call OT_fnc_money;
    private _veh = _cls createVehicle _pos;
    [_veh, getPlayerUID player] call OT_fnc_setOwner;
    clearWeaponCargoGlobal _veh;
    clearMagazineCargoGlobal _veh;
    clearBackpackCargoGlobal _veh;
    clearItemCargoGlobal _veh;

    player reveal _veh;
    format ["You bought a %1", _cls call OT_fnc_vehicleGetName] call OT_fnc_notifyMinor;
    playSound "3DEN_notificationDefault";
};

private _toVehicle = (player getVariable ["OT_shopTarget", "Self"]) isEqualTo "Vehicle";

if (_cls in OT_allClothing && !_toVehicle) exitWith {
    [1] call _pay;

    if ((backpack player != "") && (player canAdd _cls)) then {
        player addItemToBackpack _cls;
        "Clothing added to your backpack" call OT_fnc_notifyMinor;
    } else {
        player forceAddUniform _cls;
    };

    playSound "3DEN_notificationDefault";
};
if (_cls == "V_RebreatherIA") exitWith {
    [1] call _pay;

    if ((backpack player != "") && (player canAdd _cls)) then {
        player addItemToBackpack _cls;
        "Rebreather added to your backpack" call OT_fnc_notifyMinor;
    } else {
        player addVest _cls;
    };
    playSound "3DEN_notificationDefault";
};
if ((_cls isKindOf ["Launcher", configFile >> "CfgWeapons"])
    || (_cls isKindOf ["Rifle", configFile >> "CfgWeapons"])
    || (_cls isKindOf ["Pistol", configFile >> "CfgWeapons"])
) exitWith {
    [1] call _pay;

    // @todo probably add to box if possible
    player addWeaponGlobal _cls;

    playSound "3DEN_notificationDefault";
};

// Everything else goes into an inventory and can be bought several at a time
private _isMagazine = _cls isKindOf ["Default", configFile >> "CfgMagazines"];
private _isBackpack = _cls isKindOf "Bag_Base";
private _isExplosive = _cls in OT_allExplosives;
private _isIllegal = _cls in OT_illegalItems;
if (_isIllegal || { _cls in OT_allStaticBackpacks }) then { _toVehicle = false };

if (_isBackpack && !_toVehicle && { backpack player != "" }) exitWith {
    "You already have a backpack" call OT_fnc_notifyMinor;
};

// The largest number from 0 to _limit that passes the test, if every smaller number passes too
private _largest = {
    params ["_limit", "_test"];
    private _low = 0;
    private _high = _limit;
    while { _low < _high } do {
        private _count = ceil ((_low + _high) / 2);
        if (_count call _test) then { _low = _count } else { _high = _count - 1 };
    };
    _low;
};

private _wanted = [_qty, 1000] select (_qty < 1);
if (_isExplosive && { (_cost select 3) > 0 }) then {
    _wanted = _wanted min (floor (_chems / (_cost select 3)));
};
_wanted = [_wanted, { ([_this] call _getTotal) <= _money }] call _largest;

private _bought = 0;
if (_toVehicle) then {
    private _veh = vehicle player;
    // Trucks may be overloaded, but "Max" only fills them up
    _bought = if (_veh isKindOf "Truck_F" && { _qty > 0 }) then {
        _wanted;
    } else {
        [_wanted, { _veh canAdd [_cls, _this] }] call _largest;
    };
    if (_bought > 0) then {
        if (_isBackpack) exitWith { _veh addBackpackCargoGlobal [_cls, _bought] };
        if (_isMagazine) exitWith { _veh addMagazineCargoGlobal [_cls, _bought] };
        _veh addItemCargoGlobal [_cls, _bought];
    };
} else {
    if (_isBackpack) exitWith {
        player addBackpack _cls;
        _bought = 1;
    };
    while { _bought < _wanted && { player canAdd [_cls, 1] } } do {
        if (_isMagazine) then { player addMagazine _cls } else { player addItem _cls };
        _bought = _bought + 1;
    };
};

if (_bought < 1) exitWith {
    if (_toVehicle) then {
        "This vehicle is full, use a truck for more storage" call OT_fnc_notifyMinor;
    } else {
        "There is not enough room in your inventory" call OT_fnc_notifyMinor;
    };
};

if (_isExplosive) then {
    server setVariable ["reschems", _chems - ((_cost select 3) * _bought), true];
};
[_bought] call _pay;
playSound "3DEN_notificationDefault";

if (_qty isNotEqualTo 1) then {
    private _name = _cls call OT_fnc_getClassDisplayName;
    if (_bought < _qty) then {
        format ["Bought %1 of %2 x %3, that is all you can afford or carry", _bought, _qty, _name] call OT_fnc_notifyMinor;
    } else {
        format ["Bought %1 x %2", _bought, _name] call OT_fnc_notifyMinor;
    };
};

if (_isIllegal && { player call OT_fnc_unitSeenNATO }) then {
    [player] remoteExec ["OT_fnc_NATOsearch", 2, false];
};
