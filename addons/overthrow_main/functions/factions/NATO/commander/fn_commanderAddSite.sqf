/*
    Description:
    Registers a place that belongs to the commander, so that it appears when a player gets close.

    Parameters:
        _var: STRING - Variable on the spawner namespace that remembers the ID of the site
        _pos: ARRAY - Position [x, y, z]
        _code: CODE - Spawns the site, gets _params and the ID
        _params: ARRAY - Parameters for the code

    Usage: ["commanderPostSite", _pos, OT_fnc_commanderSpawnPost, []] call OT_fnc_commanderAddSite;

    Returns: Nothing
*/

params ["_var", "_pos", "_code", "_params"];

// Without interruption, or the site could spawn before its ID is known
isNil {
    private _number = [_pos, _code, _params] call OT_fnc_registerSpawner;
    spawner setVariable [_var, format ["spawn%1", _number]];
};
