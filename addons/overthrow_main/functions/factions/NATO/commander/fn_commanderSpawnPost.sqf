/*
    Description:
    Spawns the command post with the commander and his guards. Called by the virtualization when a
    player gets close.

    Parameters:
        _spawnid: STRING - ID of the site

    Returns: Nothing
*/

params ["_spawnid"];

if ((spawner getVariable ["commanderPostSite", ""]) isNotEqualTo _spawnid) exitWith {};

private _pos = server getVariable "commanderPost";
private _name = server getVariable ["commanderName", ""];
private _objects = [];

// Net and table in the middle, barriers around it with gaps in between
{
    _x params ["_class", "_distance", "_angle", "_turn"];
    private _p = _pos getPos [_distance, _angle];
    private _object = createVehicle [_class, _p, [], 0, "CAN_COLLIDE"];
    _object setDir _turn;
    _object setPosATL [_p select 0, _p select 1, 0];
    _object setVectorUp (surfaceNormal _p);
    _objects pushBack _object;
} forEach [
    ["CamoNet_BLUFOR_open_F", 0, 0, 0],
    ["Land_CampingTable_F", 1, 0, 0],
    [OT_flag_NATO, 7, 45, 0],
    [OT_NATO_Barrier_Small, 13, 0, 0],
    [OT_NATO_Barrier_Small, 13, 90, 90],
    [OT_NATO_Barrier_Small, 13, 180, 180],
    [OT_NATO_Barrier_Small, 13, 270, 270]
];
sleep 0.3;

private _vehiclePos = (_pos getPos [22, random 360]) findEmptyPosition [0, 40, OT_NATO_Vehicle_HVT];
if (_vehiclePos isNotEqualTo []) then {
    private _vehicle = createVehicle [OT_NATO_Vehicle_HVT, _vehiclePos, [], 0, "NONE"];
    _objects pushBack _vehicle;
};
sleep 0.3;

private _staff = createGroup [blufor, true];
_staff setVariable ["Vcm_Disable", true, true]; //stop him from running off
_objects pushBack _staff;

private _commander = [_staff, OT_NATO_Unit_HVT, _pos getPos [3, 180], "commander", _spawnid] call OT_fnc_commanderCreateUnit;
_commander setRank "COLONEL";
[_commander, _name] remoteExecCall ["setName", 0, _commander];
_commander disableAI "PATH";
_commander addEventHandler [
    "FiredNear",
    {
        params ["_unit"];
        _unit enableAI "PATH";
    }
];
sleep 0.3;

// The first four stay close to him, the others patrol
private _patrol = createGroup [blufor, true];
_patrol setVariable ["VCM_NORESCUE", true, true];
_objects pushBack _patrol;
private _guards = server getVariable ["commanderGuards", 0];
for "_i" from 1 to _guards do {
    private _close = _i <= 4;
    private _unit = [
        [_patrol, _staff] select _close,
        selectRandom OT_NATO_Units_LevelTwo,
        _pos getPos [[30, 7] select _close, random 360],
        "guard",
        _spawnid
    ] call OT_fnc_commanderCreateUnit;
    _unit setRank "SERGEANT";
    sleep 0.3;
};
_staff selectLeader _commander;

private _wp = _staff addWaypoint [_pos, 0];
_wp setWaypointType "GUARD";
if (_guards > 4) then {
    [_patrol, _pos, 80, 5] call CBA_fnc_taskPatrol;
};

spawner setVariable [_spawnid, _objects, false];
