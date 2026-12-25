/*
    Description:
    Spawns the target of a sabotage with its guards, and the box with explosives. Called when a
    player gets close.

    Parameters:
        _op: HASHMAP - Operation

    Usage: [_op] spawn OT_fnc_operationSpawnSabotage;

    Returns: Nothing
*/

params ["_op"];

private _pos = _op get "pos";
private _objects = _op get "objects";

private _target = createVehicle [_op get "class", _pos, [], 0, "NONE"];
_target setDir (random 360);
_target setVectorUp (surfaceNormal _pos);
_target setHitPointDamage ["hitEngine", 1];
_target setFuel 0;
_target setVehicleLock "LOCKED";
_objects pushBack _target;
_op set ["target", _target];

private _cache = _op get "cache";
private _box = createVehicle ["Box_FIA_Ammo_F", _cache, [], 0, "NONE"];
clearItemCargoGlobal _box;
clearWeaponCargoGlobal _box;
clearMagazineCargoGlobal _box;
clearBackpackCargoGlobal _box;
_box addMagazineCargoGlobal ["DemoCharge_Remote_Mag", 2];
_box addItemCargoGlobal ["ACE_Clacker", 1];
_objects pushBack _box;

[
    _op,
    [
        ["Land_PortableLight_double_F", 9, 60, 60],
        [OT_flag_NATO, 14, 150, 0],
        ["CamoNet_BLUFOR_open_F", 20, 120, 0],
        [OT_NATO_Barrier_Small, 18, 0, 0],
        [OT_NATO_Barrier_Small, 18, 180, 180],
        [OT_NATO_Barrier_Small, 18, 270, 270]
    ]
] call OT_fnc_operationSpawnCamp;

_op set ["ready", true];
