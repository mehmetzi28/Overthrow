/*
    Description:
    Puts some equipment next to the factory for every level above the first. Only for looks. It isn't
    saved, so this has to run at every start. Only on the server.

    Parameters:
        _level: NUMBER - Level of the factory

    Usage: [2] call OT_fnc_factoryProps;

    Returns: Nothing
*/

params ["_level"];

if (isNil "OT_factoryPropCount") then { OT_factoryPropCount = 0 };

private _props = ["Land_PowerGenerator_F", "Land_CratesWooden_F", "Land_PowerGenerator_F", "Land_CratesWooden_F"] select [0, (_level - 1) * 2];
{
    if (_forEachIndex < OT_factoryPropCount) then { continue };
    private _cls = _x;
    private _angle = _forEachIndex * 90;
    {
        private _pos = (OT_factoryPos getPos [20, _angle + _x]) findEmptyPosition [0, 15, _cls];
        // Not in the way of new vehicles
        if (_pos isNotEqualTo [] && { !isOnRoad _pos } && { !surfaceIsWater _pos } && { _pos distance2D OT_factoryVehicleSpawn > 20 }) exitWith {
            private _prop = createVehicle [_cls, _pos, [], 0, "CAN_COLLIDE"];
            _prop setDir _angle;
            _prop setVectorUp (surfaceNormal _pos);
        };
    } forEach [0, 30, -30, 60, -60];
    OT_factoryPropCount = _forEachIndex + 1;
} forEach _props;
