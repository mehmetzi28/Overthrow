params [["_amount", 1]];

if (OT_selling) exitWith {};
OT_selling = true;

private _town = player call OT_fnc_nearestTown;
private _standing = ([_town] call OT_fnc_support) * -1;
private _idx = lbCurSel 1500;
private _cls = lbData [1500, _idx];

if (isNil "_cls" || { _cls isEqualTo "" }) exitWith { OT_selling = false };

private _price = [_town, _cls, _standing] call OT_fnc_getSellPrice;

if (isNil "_price") exitWith { OT_selling = false };

private _target = player;
if ((player getVariable ["OT_shopTarget", "Self"]) isEqualTo "Vehicle") then {
    _target = vehicle player;
};

// Take the items first and only pay for what was really taken
private _removed = [_target, _cls, _amount] call OT_fnc_removeStock;

if (_removed > 0) then {
    // Selling a lot of one item lowers its price in this town, see OT_fnc_marketTrade
    private _total = round (_price * _removed * ([_town, _cls, _removed, true] call OT_fnc_marketTrade));
    [_total] call OT_fnc_money;
    if (_amount < 0 && _total > 100) then { [_town, round (_total / 100)] call OT_fnc_support };
} else {
    "This item is equipped or attached to a weapon, take it off before selling it" call OT_fnc_notifyMinor;
};

lbClear 1500;
private _cat = player getVariable ["OT_shopTargetCategory", ""];
[[_target, _cat] call OT_fnc_unitStock, _town, _standing] call OT_fnc_sellDialog;

OT_selling = false;
