/*
    Description:
    Removes loose items of one class from a unit or a vehicle and reports how many really left it.
    Class names are the ones returned by OT_fnc_unitStock. Anything equipped by a unit, or attached to
    or loaded in a weapon, is left alone. Attachments and magazines of weapons removed from a vehicle
    stay behind as loose items.

    Parameters:
        _target: OBJECT - Unit (local) or vehicle/container to remove the items from
        _cls: STRING - Class name of the item
        _amount: NUMBER - Maximum amount to remove, -1 for all of them

    Usage:
    private _removed = [player, "OT_Ganja", 5] call OT_fnc_removeStock;

    Returns: NUMBER - Amount that was removed
*/

params ["_target", "_cls", ["_amount", -1]];

if (_amount < 0) then { _amount = 1e6 };

private _removed = 0;

// Unscheduled, so that nothing else can take the same items while they are being counted
isNil {
    // OT_fnc_unitStock shortens the class names of TFAR radios
    private _isTFAR = OT_hasTFAR && { (_cls select [0, 3]) == "tf_" };
    private _fnc_matches = {
        params ["_itemcls"];
        _itemcls == _cls || { _isTFAR && { (_itemcls find _cls) isEqualTo 0 } }
    };
    private _isWeapon = isClass (configFile >> "CfgWeapons" >> _cls) && { getNumber (configFile >> "CfgWeapons" >> _cls >> "type") in [1, 2, 4, 5] };
    private _isMagazine = isClass (configFile >> "CfgMagazines" >> _cls);

    if (_target isKindOf "CAManBase") exitWith {
        private _fnc_loose = {
            ((uniformItems _target) + (vestItems _target) + (backpackItems _target)) select {
                [_x] call _fnc_matches || { _isWeapon && { (_x call BIS_fnc_baseWeapon) == _cls } }
            }
        };
        private _loose = call _fnc_loose;
        {
            if (_isMagazine) then {
                _target removeMagazine _x;
            } else {
                _target removeItem _x;
            };
        } forEach (_loose select [0, _amount]);
        _removed = (count _loose) - (count (call _fnc_loose));
    };

    {
        private _container = _x;
        if (_removed >= _amount) exitWith {};

        // Weapons, one by one because of their attachments
        if (_isWeapon) then {
            private _weapons = weaponsItemsCargo _container;
            private _sold = [];
            private _kept = [];
            {
                if (_removed < _amount && { (_x select 0) == _cls || { ((_x select 0) call BIS_fnc_baseWeapon) == _cls } }) then {
                    _sold pushBack _x;
                    _removed = _removed + 1;
                } else {
                    _kept pushBack _x;
                };
            } forEach _weapons;
            if (_sold isEqualTo []) then { continue };

            clearWeaponCargoGlobal _container;
            {
                _container addWeaponWithAttachmentsCargoGlobal [_x, 1];
            } forEach _kept;
            {
                _x params ["", "_muzzle", "_pointer", "_optic", "_primaryMag", "_secondaryMag", "_bipod"];
                {
                    if (_x isNotEqualTo "") then { _container addItemCargoGlobal [_x, 1] };
                } forEach [_muzzle, _pointer, _optic, _bipod];
                {
                    if (_x isNotEqualTo []) then { _container addMagazineAmmoCargo [_x select 0, 1, _x select 1] };
                } forEach [_primaryMag, _secondaryMag];
            } forEach _sold;
            continue;
        };

        private _fnc_take = {
            params ["_cargo", "_remove"];
            private _found = _cargo select { [_x] call _fnc_matches };
            {
                private _thiscls = _x;
                private _num = ({ _x isEqualTo _thiscls } count _found) min (_amount - _removed);
                if (_num > 0) then {
                    [_container, _thiscls, _num] call _remove;
                    _removed = _removed + _num;
                };
            } forEach (_found arrayIntersect _found);
        };

        if (_isMagazine) then {
            [magazineCargo _container, CBA_fnc_removeMagazineCargo] call _fnc_take;
        } else {
            if (_cls isKindOf "Bag_Base") then {
                [backpackCargo _container, CBA_fnc_removeBackpackCargo] call _fnc_take;
            } else {
                [itemCargo _container, CBA_fnc_removeItemCargo] call _fnc_take;
                // Binoculars and similar items are stored as weapons
                [weaponCargo _container, CBA_fnc_removeWeaponCargo] call _fnc_take;
            };
        };
    } forEach ([_target] + ((everyContainer _target) apply { _x select 1 }));
};

_removed;
