/*
    Description:
    Runs code once no player is near an object anymore. Checks every few seconds instead of every
    frame, because there can be over a hundred objects waiting after a battle.

    Parameters:
        _object: OBJECT or ARRAY - Object or position that has to be out of spawn distance
        _code: CODE - Code to run
        _args: ANY - Passed to the code

    Usage: [_vehicle, { deleteVehicle (_this select 0) }, [_vehicle]] call OT_fnc_runWhenAway;

    Returns: Nothing
*/

[
    {
        params ["_object", "_code", "_args"];
        if ([_object] call OT_fnc_inSpawnDistance) exitWith {
            _this call OT_fnc_runWhenAway;
        };
        _args call _code;
    },
    _this,
    // Spread the checks out, so they don't all happen in the same frame
    2 + random 2
] call CBA_fnc_waitAndExecute;
