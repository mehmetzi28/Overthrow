params ["_user"];

private _range = 150;
private _time = 15;

private _veh = objectParent _user;
if (_veh isEqualTo _user) exitWith {};
if ((driver _veh) isNotEqualTo _user) exitWith {
    "Loot must be initiated by the driver of this vehicle" call OT_fnc_notifyMinor;
};
if !(_veh isKindOf "OT_I_Truck_recovery") exitWith {
    "This command is only available when using a Recovery truck" call OT_fnc_notifyMinor;
};

if (isPlayer _user) then {
    _veh enableSimulation false;
    [_time, _veh] spawn {
        params ["_time", "_veh"];
        sleep (_time + 5);
        _veh enableSimulation true;
        //Fail safe for user input disabled.
    };
    format ["Looting all bodies, wrecks and item piles within %1m", _range] call OT_fnc_notifyMinor;
    [_time, false] call OT_fnc_progressBar;
} else {
    _user globalChat format ["Looting bodies, wrecks and item piles within %1m using Recovery vehicle", _range];
};

sleep _time;

// Get loose weapons and items
private _countWeaponHolders = 0;
// WeaponHolderSimulated = dropped weapons from bodies. Bodies inside the range may drop their
// weapons outside of it and they would get deleted when the body is looted, so loot dropped weapons
// 10m further than bodies. It is still possible that the weapon has flown more than 10m outside the
// range, in which case it is lost.
private _weaponHolders = (_veh nearObjects ["WeaponHolder", _range]) + (_veh nearEntities ["WeaponHolderSimulated", (_range + 10)]);
{
    private _weaponHolder = _x;

    // Weapon holder may be any pile of stuff on the ground, not just weapons dropped from corpses,
    // so we have to treat it as a generic container that might contain any items.
    [_weaponHolder, _veh] call OT_fnc_dumpContainer;

    deleteVehicle _weaponHolder;
    _countWeaponHolders = _countWeaponHolders + 1;
} forEach _weaponHolders;

// Get the bodies. This code can be simplified in Arma 3 version 2.18 with the new syntax 3 of
// nearEntities. https://community.bistudio.com/wiki/nearEntities
private _countBodies = 0;
{
    // Some bodies are inside vehicles, so we search through the crew of every vehicle we find.
    // Luckily every man is crew of itself so the same code also works for bodies on the ground.
    private _vehicleOrMan = _x;
    {
        private _body = _x;
        if (!alive _body) then {
            [_body, _veh] call OT_fnc_dumpUnitLoadout;

            [_body] call OT_fnc_cleanupUnit;
            _countBodies = _countBodies + 1;
        };
    } forEach crew _vehicleOrMan;
} forEach (_veh nearObjects ["AllVehicles", _range]);

// Salvage the wrecks. The bodies inside them were already looted above.
private _countWrecks = 0;
private _countSteel = 0;
private _countPlastic = 0;
{
    ((typeOf _x) call OT_fnc_getSalvageYield) params ["_steel", "_plastic"];
    _countSteel = _countSteel + _steel;
    _countPlastic = _countPlastic + _plastic;
    _countWrecks = _countWrecks + 1;
    [_x] call OT_fnc_cleanupVehicle;
} forEach (vehicles select {
    !alive _x
        && { (_x distance _veh) <= _range }
        && { !(_x isKindOf "StaticWeapon") }
        && { _x isKindOf "LandVehicle" || _x isKindOf "Air" || _x isKindOf "Ship" }
});
if (_countSteel > 0) then { _veh addItemCargoGlobal ["OT_Steel", _countSteel] };
if (_countPlastic > 0) then { _veh addItemCargoGlobal ["OT_Plastic", _countPlastic] };

if (isPlayer _user) then {
    _veh enableSimulation true;
    format ["Looted %1 item piles, %2 bodies and %3 wrecks (%4 x Steel, %5 x Plastic) into this truck", _countWeaponHolders, _countBodies, _countWrecks, _countSteel, _countPlastic] call OT_fnc_notifyMinor;
} else {
    _user globalChat format ["All done! Looted %1 item piles, %2 bodies and %3 wrecks", _countWeaponHolders, _countBodies, _countWrecks];
};
