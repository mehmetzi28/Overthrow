/*
    Description:
    Deletes old bodies, wrecks and weapons dropped by bodies once no player is near them. Runs
    regularly on the server.
    Something is only deleted after it was left alone for _maxAge seconds, so there is time to come
    back and loot it. Bodies of players and recruits, owned vehicles and piles of items that were
    put on the ground are never touched.

    Parameters:
        _maxAge: NUMBER - Seconds that have to pass before something is deleted

    Usage:
    [30 * 60] call OT_fnc_cleanupBattlefield;

    Returns: NUMBER - Amount of deleted objects
*/

params [["_maxAge", 1800]];

if !(isServer) exitWith { 0 };

private _deleted = 0;

private _fnc_isOld = {
    params ["_object"];
    // Start counting again when somebody is around
    if ([_object] call OT_fnc_inSpawnDistance) exitWith {
        _object setVariable ["OT_abandonedSince", nil];
        false;
    };
    private _since = _object getVariable "OT_abandonedSince";
    if (isNil "_since") exitWith {
        _object setVariable ["OT_abandonedSince", time];
        false;
    };
    (time - _since) >= _maxAge;
};

{
    if (!(_x call OT_fnc_hasOwner) && { !((_x getVariable ["player_uid", false]) isEqualType "") } && { [_x] call _fnc_isOld }) then {
        [_x] call OT_fnc_cleanupUnit;
        _deleted = _deleted + 1;
    };
} forEach allDeadMen;

{
    // A wreck with a player's or a recruit's body inside stays as well
    if (!alive _x && { !(_x call OT_fnc_hasOwner) } && { (crew _x) isEqualTo [] } && { [_x] call _fnc_isOld }) then {
        [_x] call OT_fnc_cleanupVehicle;
        _deleted = _deleted + 1;
    };
} forEach vehicles;

{
    if ([_x] call _fnc_isOld) then {
        deleteVehicle _x;
        _deleted = _deleted + 1;
    };
} forEach (entities "WeaponHolderSimulated");

if (_deleted > 0) then {
    diag_log format ["Overthrow: Cleaned up %1 abandoned bodies, wrecks and weapons", _deleted];
};

_deleted;
