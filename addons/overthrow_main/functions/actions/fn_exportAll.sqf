private _target = vehicle player;
if (_target isEqualTo player) exitWith {};

if ((nearestObjects [player, OT_portBuilding, 30]) isEqualTo []) exitWith {};

// Without this, pressing the button again during the progress bar paid for the same cargo twice
if (missionNamespace getVariable ["OT_exporting", false]) exitWith {
    "Already exporting, please wait" call OT_fnc_notifyMinor;
};
OT_exporting = true;

private _town = player call OT_fnc_nearestTown;
private _doillegal = false;
if (_town in (server getVariable ["NATOabandoned", []])) then {
    _doillegal = true;
} else {
    hint format ["Only legal items may be exported while NATO controls %1", _town];
};

"Exporting inventory" call OT_fnc_notifyMinor;
[5, false] call OT_fnc_progressBar;
sleep 5;

if (!alive player || { !alive _target } || { (vehicle player) isNotEqualTo _target } || { (nearestObjects [player, OT_portBuilding, 30]) isEqualTo [] }) exitWith {
    OT_exporting = false;
    "Export cancelled, you left the port or the vehicle" call OT_fnc_notifyMinor;
};

// Everything can be sold, so detach attachments and unload magazines to sell them separately
if (_doillegal) then {
    isNil {
        {
            private _container = _x;
            private _weapons = weaponsItemsCargo _container;
            if (_weapons isNotEqualTo []) then {
                clearWeaponCargoGlobal _container;
                {
                    [_x, 1, _container] call OT_fnc_dumpWeapon;
                } forEach _weapons;
            };
        } forEach ([_target] + ((everyContainer _target) apply { _x select 1 }));
    };
};

private _combinedItems = OT_allItems + OT_allBackpacks + OT_Resources;
private _total = 0;

// Backpacks and vests go last, otherwise the items inside them would be lost
private _stock = _target call OT_fnc_unitStock;
private _fnc_isContainer = {
    params ["_cls"];
    _cls isKindOf "Bag_Base" || { getText (configFile >> "CfgWeapons" >> _cls >> "ItemInfo" >> "containerClass") isNotEqualTo "" }
};
_stock = (_stock select { !([_x select 0] call _fnc_isContainer) }) + (_stock select { [_x select 0] call _fnc_isContainer });

{
    _x params ["_cls"];
    if ((_doillegal || _cls in _combinedItems) && !(_cls in OT_allClothing)) then {
        private _baseprice = [OT_nation, _cls, 0] call OT_fnc_getSellPrice;
        private _costprice = round (_baseprice * 0.6); //The cost of export
        if (_cls in OT_allDrugs) then {
            _costprice = round (_baseprice * 0.5);
        };
        if (_cls in OT_illegalItems) then {
            _costprice = round (_baseprice * 0.3);
        };

        // Only pay for what was really taken
        private _removed = [_target, _cls] call OT_fnc_removeStock;
        _total = _total + (_costprice * _removed);
    };
} forEach _stock;

[_total] call OT_fnc_money;
OT_exporting = false;
