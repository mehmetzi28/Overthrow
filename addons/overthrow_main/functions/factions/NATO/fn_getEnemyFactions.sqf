/*
	Description:
	Lists every loaded BLUFOR faction that can occupy the map: it needs vehicles and
	enough infantry to fill a squad. The map's default faction is always listed first.

	Parameters: None

	Returns: ARRAY of [class name, display name, flag]

	Usage: call OT_fnc_getEnemyFactions;
*/

// Counting infantry walks through all of CfgVehicles, so only do it once
if (!isNil "OT_enemyFactions") exitWith { OT_enemyFactions };

private _infantry = createHashMap;
{
    private _name = toLowerANSI (configName _x);
    if (["crew", "pilot", "diver", "unarmed", "story", "vr_"] findIf { _x in _name } != -1) then { continue };
    if !(configName _x isKindOf "CAManBase") then { continue };
    private _faction = toLowerANSI (getText (_x >> "faction"));
    _infantry set [_faction, (_infantry getOrDefault [_faction, 0]) + 1];
} forEach ("(getNumber (_x >> 'scope') == 2) && { getNumber (_x >> 'side') == 1 }" configClasses (configFile >> "CfgVehicles"));

// The gendarmerie and CTRG already have their own part in the campaign
private _excluded = ["blu_gen_f", "blu_ctrg_f"];

private _default = [];
private _list = [];
{
    _x params ["_cls", "_title", "_side", "_flag"];
    if (_cls isEqualTo OT_mapFaction) then {
        _default = [[_cls, format ["%1 (map default)", _title], _flag]];
        continue;
    };
    if (_side isNotEqualTo 1 || { toLowerANSI _cls in _excluded }) then { continue };
    if (_infantry getOrDefault [toLowerANSI _cls, 0] < 6) then { continue };
    // Title first, so that sorting is alphabetical
    _list pushBack [_title, _cls, _flag];
} forEach OT_allFactions;
if (_default isEqualTo []) then { _default = [[OT_mapFaction, "Map default", ""]] };

_list sort true;
OT_enemyFactions = _default + (_list apply { [_x # 1, _x # 0, _x # 2] });
OT_enemyFactions
