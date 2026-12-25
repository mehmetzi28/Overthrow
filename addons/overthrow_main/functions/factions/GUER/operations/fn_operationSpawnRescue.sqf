/*
    Description:
    Spawns the prison camp. Called when a player gets close.

    Parameters:
        _op: HASHMAP - Operation

    Usage: [_op] spawn OT_fnc_operationSpawnRescue;

    Returns: Nothing
*/

params ["_op"];

private _pos = _op get "pos";

// Wire on three sides, the south is open so that they can walk out
[
    _op,
    [
        ["Land_Razorwire_F", 7, 0, 0],
        ["Land_Razorwire_F", 7, 90, 90],
        ["Land_Razorwire_F", 7, 270, 270],
        ["Land_PortableLight_double_F", 6, 45, 45],
        ["CamoNet_BLUFOR_open_F", 20, 120, 0],
        [OT_flag_NATO, 12, 150, 0],
        [OT_NATO_Barrier_Small, 18, 200, 200],
        [OT_NATO_Barrier_Small, 18, 320, 320]
    ]
] call OT_fnc_operationSpawnCamp;

private _prisoners = [];
for "_i" from 1 to (_op get "amount") do {
    // Everybody in their own group, or they would keep a formation
    private _group = createGroup [civilian, true];
    _group setVariable ["Vcm_Disable", true, true];
    private _unit = _group createUnit [OT_civType_local, _pos getPos [1.5, _i * 120], [], 0, "NONE"];
    [_unit, call OT_fnc_randomLocalIdentity] call OT_fnc_applyIdentity;
    _unit setVariable ["notalk", true, true]; //Tells Overthrow this guy cannot be recruited etc
    _unit setVariable ["shopcheck", true]; //Tells the cleanup of crowded towns to leave them alone
    _unit setCaptive true;
    _unit allowFleeing 0;
    _unit setBehaviour "CARELESS";
    _unit setSpeedMode "FULL";
    _unit setDir (_i * 120);
    _unit disableAI "MOVE";
    _unit disableAI "ANIM";
    [_unit, "Acts_AidlPsitMstpSsurWnonDnon01"] remoteExec ["switchMove", 0, false];
    _unit setVariable ["OT_escort", objNull, true];

    [
        _unit,
        [
            "Free the prisoners",
            {
                params ["_target", "_caller"];
                [_target, _caller] remoteExecCall ["OT_fnc_operationFreePrisoners", 2, false];
            },
            nil,
            6,
            true,
            true,
            "",
            "alive _target && { (_target getVariable ['OT_escort', objNull]) isNotEqualTo _this }",
            4
        ]
    ] remoteExec ["addAction", 0, _unit];

    _prisoners pushBack _unit;
    (_op get "objects") pushBack _unit;
    sleep 0.3;
};

_op set ["prisoners", _prisoners];
_op set ["escort", objNull];
_op set ["living", count _prisoners];
_op set ["ready", true];
