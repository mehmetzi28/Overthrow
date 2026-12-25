/*
    Description:
    Lets the player sell one of their vehicles parked near a car or boat dealer.

    Parameters:
        _boats: BOOL - True at a boat dealer, false at a car dealer

    Usage: [false] call OT_fnc_sellVehicle;
*/

params [["_boats", false]];

private _classes = if (_boats) then {
    (OT_boats apply { _x select 0 }) + OT_allBoats;
} else {
    OT_allVehicles;
};

private _vehicles = (nearestObjects [player, [["LandVehicle", "Air"], ["Ship"]] select _boats, 60]) select {
    alive _x
        && { typeOf _x in _classes }
        && { _x call OT_fnc_playerIsOwner }
        && { (_x call OT_fnc_getVehicleSellPrice) > 0 };
};

if (_vehicles isEqualTo []) exitWith {
    "Park the vehicle you want to sell within 60 m, it has to be yours and something this dealer trades in" call OT_fnc_notifyMinor;
};

private _options = ["<t align='center' size='1.5'>Sell Vehicle</t><br/><br/><t align='center' size='0.8'>Dealers pay less for damaged vehicles, and much less for stolen ones</t>"];

{
    private _stolen = ["", ", stolen"] select (_x getVariable ["stolen", false]);
    private _price = _x call OT_fnc_getVehicleSellPrice;
    _options pushBack [
        format ["%1 ($%2%3)", (typeOf _x) call OT_fnc_vehicleGetName, [_price, 1, 0, true] call CBA_fnc_formatNumber, _stolen],
        {
            params ["_vehicle", "_price"];

            if (!alive _vehicle || { !(_vehicle call OT_fnc_playerIsOwner) } || { player distance _vehicle > 80 }) exitWith {
                "That vehicle is no longer available" call OT_fnc_notifyMinor;
            };
            if ((crew _vehicle) findIf { alive _x } != -1) exitWith {
                "Everyone has to get out of the vehicle first" call OT_fnc_notifyMinor;
            };
            if (!isNull (_vehicle getVariable ["OT_attachedWeapon", objNull])) exitWith {
                "The dealer won't take a vehicle with a weapon attached" call OT_fnc_notifyMinor;
            };
            private _cargo = (itemCargo _vehicle) + (magazineCargo _vehicle) + (weaponCargo _vehicle) + (backpackCargo _vehicle);
            if (_cargo isNotEqualTo []) exitWith {
                "Empty the vehicle's inventory first" call OT_fnc_notifyMinor;
            };

            // It may have been damaged since the price was offered
            _price = _price min (_vehicle call OT_fnc_getVehicleSellPrice);
            private _name = (typeOf _vehicle) call OT_fnc_vehicleGetName;

            // Nobody owns it from here on, so it can't be sold twice while it is being deleted
            [_vehicle, "sold"] call OT_fnc_setOwner;
            [_vehicle] call OT_fnc_cleanupVehicle;
            [_price, format ["Sold %1", _name]] call OT_fnc_money;
        },
        [_x, _price]
    ];
} forEach (_vehicles select [0, 5]);

_options pushBack ["Cancel", {}];
_options call OT_fnc_playerDecision;
