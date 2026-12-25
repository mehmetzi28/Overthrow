/*
    Description:
    Removes a place that belongs to the commander once no player is near it anymore.

    Parameters:
        _var: STRING - Variable on the spawner namespace that remembers the ID of the site
        _pos: ARRAY - Position of the site

    Usage: ["commanderPostSite", _pos] call OT_fnc_commanderRemoveSite;

    Returns: Nothing
*/

params ["_var", "_pos"];

private _id = spawner getVariable [_var, ""];
spawner setVariable [_var, ""];
if (_id isEqualTo "") exitWith {};

[
    _pos,
    {
        _this spawn {
            params ["_id"];
            private _idx = OT_allSpawners findIf { (_x select 0) isEqualTo _id };
            if (_idx isEqualTo -1) exitWith {};
            private _entry = OT_allSpawners select _idx;
            _id call OT_fnc_deregisterSpawner;

            // What spawns after the clean up would never be deleted
            waitUntil {
                sleep 1;
                scriptDone (_entry param [6, scriptNull]);
            };
            private _spawnedIdx = OT_allSpawned find _id;
            if (_spawnedIdx isNotEqualTo -1) then {
                OT_allSpawned deleteAt _spawnedIdx;
                _entry spawn OT_fnc_despawn;
            };
        };
    },
    [_id]
] call OT_fnc_runWhenAway;
