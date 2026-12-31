private _target = vehicle player;
if (_target isEqualTo player) then {
    _target = OT_warehouseTarget;
};

if (isNil "_target" || { isNull _target }) exitWith {};

private _objects = [];
private _b = player call OT_fnc_nearestRealEstate;
if (_b isEqualType []) then {
    private _building = _b select 0;
    if ((typeOf _building) == OT_warehouse && _building call OT_fnc_hasOwner) then {
        _objects pushBack _building;
    };
};

if (_objects isEqualTo []) exitWith {
    "No warehouse within range" call OT_fnc_notifyMinor;
};

[_target, (_objects select 0)] call OT_fnc_transferHelper;
