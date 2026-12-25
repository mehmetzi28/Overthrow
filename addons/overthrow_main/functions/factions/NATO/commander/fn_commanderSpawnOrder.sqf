/*
    Description:
    Spawns the men that carry out the current order of the commander. Their leader carries the
    papers. Called by the virtualization when a player gets close.

    Parameters:
        _type: NUMBER - 0 night watch, 1 snipers, 2 roadblock, 3 crackdown
        _pos: ARRAY - Position
        _town: STRING - Name of the town
        _spawnid: STRING - ID of the site

    Returns: Nothing
*/

params ["_type", "_pos", "_town", "_spawnid"];

private _order = server getVariable ["commanderOrder", []];
if (_order isEqualTo [] || { (spawner getVariable ["commanderOrderSite", ""]) isNotEqualTo _spawnid }) exitWith {};
private _men = _order select 3;

private _objects = [];
private _group = createGroup [blufor, true];
_group setVariable ["VCM_TOUGHSQUAD", true, true];
_group setVariable ["VCM_NORESCUE", true, true];
_objects pushBack _group;

private _start = _pos;
if (_type isEqualTo 2) then {
    private _road = [_pos, 50] call BIS_fnc_nearestRoad;
    private _dir = 0;
    if !(isNull _road) then {
        private _connected = roadsConnectedTo _road;
        if (_connected isNotEqualTo []) then { _dir = _road getDir (_connected select 0) };
    };

    // Mines would stay behind when the roadblock is removed
    private _template = OT_tpl_checkpoint select { (_x select 0) isNotEqualTo "Site_Minefield" };
    {
        _objects pushBack _x;
        if (_x isKindOf "StaticWeapon") then {
            private _gunners = createVehicleCrew _x;
            private _crew = units _gunners;
            _crew joinSilent _group;
            {
                _x setVariable ["OT_commanderRole", ["gunner", _spawnid]];
            } forEach _crew;
        };
    } forEach ([_pos, _dir, _template] call BIS_fnc_objectsMapper);
    _start = _pos getPos [7, _dir - 90];
    sleep 0.5;
};

private _leader = [_group, OT_NATO_Unit_TeamLeader, _start, "leader", _spawnid] call OT_fnc_commanderCreateUnit;
_leader setRank "CAPTAIN";
_group selectLeader _leader;
sleep 0.3;

for "_i" from 2 to _men do {
    private _class = selectRandom OT_NATO_Units_LevelTwo;
    if (_type isEqualTo 1) then {
        _class = [OT_NATO_Unit_Sniper, OT_NATO_Unit_Spotter] select (_i % 2);
    };
    private _unit = [_group, _class, _start, "soldier", _spawnid] call OT_fnc_commanderCreateUnit;
    if (_type isEqualTo 1) then {
        _unit setUnitPos "MIDDLE";
    };
    sleep 0.3;
};

switch (_type) do {
    case 0: {
        {
            if (hmd _x isEqualTo "") then { _x linkItem "NVGoggles" };
        } forEach (units _group);
        [_group, server getVariable _town, 250, 6] call CBA_fnc_taskPatrol;

        // They light up the area they are searching
        [_leader] spawn {
            params ["_leader"];
            while { alive _leader } do {
                if (sunOrMoon < 0.5) then {
                    private _p = _leader getPos [50 + random 100, random 360];
                    private _flare = createVehicle ["F_40mm_White", [_p select 0, _p select 1, 180], [], 0, "NONE"];
                    _flare setVelocity [0, 0, -1];
                };
                sleep (50 + random 50);
            };
        };
    };
    case 1: {
        _group setBehaviour "STEALTH";
        _group setCombatMode "RED";
        {
            // They move again once one of them is hit
            _x disableAI "PATH";
            _x setDir (_x getDir (server getVariable _town));
        } forEach (units _group);
        _group setFormDir (_pos getDir (server getVariable _town));
    };
    case 2: {
        // Searches people that pass, the same as at any other checkpoint
        _group spawn OT_fnc_initNATOCheckpoint;
    };
    default {
        [_group, server getVariable _town, 150, 6] call CBA_fnc_taskPatrol;
    };
};

spawner setVariable [_spawnid, _objects, false];
