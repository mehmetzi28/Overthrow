/*
	Description:
	Settles which faction occupies the map once a campaign is started or loaded.
	A choice saved with the campaign wins, then the lobby setting.

	Must run on the server, before OT_fnc_initNATO.

	Parameters: None

	Usage: call OT_fnc_selectEnemyFaction;
*/

private _faction = server getVariable ["OT_enemyFaction", OT_lobbyFaction];

if ((call OT_fnc_getEnemyFactions) findIf { _x # 0 isEqualTo _faction } == -1) then {
    // Leave the saved choice alone, so it's back once the missing mod is loaded again
    diag_log format ["Overthrow: Faction %1 isn't loaded, using the map default", _faction];
    format ["The enemy faction of this campaign (%1) isn't loaded.\nUsing the map default instead.", _faction] remoteExec ["hint", 0, false];
    _faction = OT_mapFaction;
} else {
    server setVariable ["OT_enemyFaction", _faction, true];
};

OT_faction_NATO = _faction;
publicVariable "OT_faction_NATO";
diag_log format ["Overthrow: Enemy faction is %1", _faction];

if (_faction isNotEqualTo OT_mapFaction) then {
    [_faction] call OT_fnc_NATOselectVehicles;
};
