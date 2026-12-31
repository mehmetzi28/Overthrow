/*
    Description:
    Spawns a few bandits who guard something for a job. They don't belong to a gang.

    Parameters:
        _pos: ARRAY - What they guard
        _count: NUMBER

    Usage: [_pos, 3] call OT_fnc_jobSpawnBandits;

    Returns: GROUP
*/

params ["_pos", "_count"];

private _group = createGroup [opfor, true];
_group setVariable ["VCM_TOUGHSQUAD", true, true];
_group setVariable ["VCM_NORESCUE", true, true];

for "_i" from 1 to _count do {
    private _unit = _group createUnit [OT_CRIM_Unit, _pos getPos [6 + random 8, random 360], [], 2, "NONE"];
    // A civilian class, it only becomes an enemy in this group
    [_unit] joinSilent grpNull;
    [_unit] joinSilent _group;

    private _loadout = [
        format ["jobbandit%1", _i],
        OT_CRIMBaseLoadout,
        [[selectRandom (OT_CRIM_Weapons + OT_crimCheapRifles)]]
    ] call OT_fnc_getRandomLoadout;
    _unit setUnitLoadout [_loadout, true];

    private _identity = call OT_fnc_randomLocalIdentity;
    _identity set [1, selectRandom OT_CRIM_Clothes];
    _identity set [3, selectRandom OT_CRIM_Goggles];
    _identity pushBack (selectRandom OT_voices_local);
    [_unit, _identity] call OT_fnc_applyIdentity;

    // Counts as a criminal, killing one pays a little
    _unit setVariable ["criminal", true, true];
    _unit setSkill (0.3 + random 0.3);
    _unit setBehaviour "SAFE";
    _unit addEventHandler ["Dammaged", OT_fnc_EnemyDamagedHandler];
};

[_group, _pos, 30, 4] call CBA_fnc_taskPatrol;
_group;
