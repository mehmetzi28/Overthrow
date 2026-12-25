params ["_player"];
if !(_player getVariable ["OT_loaded", false]) exitWith {};

private _uid = getPlayerUID _player;
private _data = [];

{
    private _v = _player getVariable _x;
    if (!isNil "_v") then {
        if (_x isEqualTo "home" && !(_v isEqualType [])) then {
            private _owned = (_player getVariable "owned");
            if (_owned isEqualTo []) then {
                diag_log format ["Warning: Player %1 owns no buildings to be set as home", name _player];
                //fallback to current pos
                _v = getPos _player;
            } else {
                private _buildid = _owned select 0;
                private _pos = buildingpositions getVariable [_buildid, []];
                if (_pos isEqualTo []) then {
                    //fallback to current pos
                    _v = getPos _player;
                } else {
                    _v = _pos;
                };
            };
        };
        _data pushBack [_x, _v];
    };
} forEach (allVariables _player select {
    _x = toLower _x;
    !(_x in ["ot_loaded", "morale", "player_uid", "hiding", "randomvalue", "saved3deninventory", "babe_em_vars", "marta_reveal"])
        && { !("diwako_dui" in _x) } // Diwako DUI
        && { !("bettinv_" in _x) } // Better Inventory..?
        && { !("emr_main" in _x) } // Enhanced Movement rework
        && { !((_x select [0, 4]) in ["ace_", "cba_", "bis_", "aur_", "l_es"]) }
        && { !((_x select [0, 3]) in ["sa_", "ar_"]) }
        && { !((_x select [0, 7]) in ["@attack", "@counte", "@assaul"]) } // AI mods, not serializable
        && { (_x select [0, 11]) != "missiondata" }
        && { !((_x select [0, 9]) in ["seencache", "essp_core"]) };
});

// This runs every 30 seconds for every player, so only send what has changed
if ((players_NS getVariable [_uid, []]) isNotEqualTo _data) then {
    // Copied because the arrays in it are changed in place later
    players_NS setVariable [_uid, +_data, true];
};
private _loadoutVar = format ["loadout%1", _uid];
private _loadout = getUnitLoadout _player;
if ((players_NS getVariable [_loadoutVar, []]) isNotEqualTo _loadout) then {
    players_NS setVariable [_loadoutVar, _loadout, true];
};
