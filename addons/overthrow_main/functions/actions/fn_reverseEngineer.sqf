private _idx = lbCurSel 1500;
private _cls = lbData [1500, _idx];
private _cost = cost getVariable [_cls, []];
private _blueprints = server getVariable ["GEURblueprints", []];
if (_cost isNotEqualTo [] && !(_cls in _blueprints)) then {
    // Take the item first, the blueprint isn't free
    private _taken = false;
    if (!(_cls isKindOf "Bag_Base") && _cls isKindOf "AllVehicles") then {
        // The same vehicles that the dialog lists
        private _vehicles = (OT_factoryPos nearObjects ["AllVehicles", 100]) select {
            typeOf _x isEqualTo _cls && { alive _x } && { damage _x isEqualTo 0 } && { unitIsUAV _x || { (crew _x) isEqualTo [] } }
        };
        if (_vehicles isNotEqualTo []) then {
            deleteVehicle (_vehicles select 0);
            _taken = true;
        };
    } else {
        _taken = ([player, _cls, 1] call OT_fnc_removeStock) > 0;
        if (!_taken) then {
            // Not in a pocket or bag, so maybe in the hands or on the back
            private _weapon = (weapons player) findIf { (_x call BIS_fnc_baseWeapon) == _cls };
            if (_weapon isNotEqualTo -1) then {
                player removeWeapon ((weapons player) select _weapon);
                _taken = true;
            };
        };
    };
    if (!_taken) exitWith {
        "Put the item in your inventory first, or leave the vehicle undamaged and empty at the factory" call OT_fnc_notifyMinor;
    };

    _blueprints pushBack _cls;
    server setVariable ["GEURblueprints", _blueprints, true];
    closeDialog 0;
    "Item is now available for production" call OT_fnc_notifyMinor;
} else {
    "Cannot reverse-engineer this item, please report it on the Overthrow: New Eden mod page" call OT_fnc_notifyMinor;
};
