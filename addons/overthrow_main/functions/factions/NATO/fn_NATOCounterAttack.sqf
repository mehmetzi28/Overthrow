/*
    Description:
    NATO tries to retake a town, base, airfield or radio tower from the resistance. The players are
    warned about 5 minutes before the troops leave, and the battle is decided 10 minutes after that
    at the earliest. Has to be spawned on the server.

    Parameters:
        _place: STRING - Name of the town or objective
        _strength: SCALAR - Resources NATO spends on the attack

    Usage: ["Kavala", 1000] spawn OT_fnc_NATOCounterAttack;

    Returns: Nothing
*/

params ["_place", "_strength"];

private _pos = server getVariable _place;

server setVariable ["NATOattacking", _place, true];
server setVariable ["NATOlastcounter", _place, true];
diag_log format ["Overthrow: Counter-attacking %1", _place];

// The same place can be attacked more than once, so every attack needs its own task
private _tskid = format ["attack%1%2", _place, floor time];
[
    independent,
    [_tskid],
    [
        format ["NATO is preparing to retake %1. The first troops leave in about 5 minutes, and the battle starts about 10 minutes later.<br/><br/>Hold the area within 200 m until NATO gives up. Soldiers you garrisoned there will fight as well.", _place],
        format ["Defend %1", _place],
        _tskid
    ],
    _pos,
    1,
    2,
    true,
    "Defend",
    true
] call BIS_fnc_taskCreate;
format ["NATO is preparing to retake %1. Get ready to defend it", _place] remoteExec ["OT_fnc_notifyMinor", 0, false];

//Sneaky recon team first
_pos spawn OT_fnc_NATOSupportRecon;
sleep (270 + random 60);

// Nobody loses anything while everybody is away
if ((allPlayers - (entities "HeadlessClient_F")) isEqualTo []) exitWith {
    diag_log format ["Overthrow: Counter-attack on %1 called off, there are no players", _place];
    [_tskid] call BIS_fnc_deleteTask;
    isNil {
        server setVariable ["NATOresources", (server getVariable ["NATOresources", 0]) + _strength, true];
    };
    server setVariable ["NATOlastattack", time, true];
    server setVariable ["NATOattacking", "", true];
};

server setVariable ["NATOattackstart", time, true];
format ["NATO troops are on their way to %1", _place] remoteExec ["OT_fnc_notifyMinor", 0, false];

private _fail = {
    params ["_tskid", "_place"];
    [_place, 15] call OT_fnc_stability; // Only does something for towns
    [_tskid, "SUCCEEDED", true] spawn BIS_fnc_taskSetState;
    format ["NATO has failed to retake %1", _place] remoteExec ["OT_fnc_notifyGood", 0, false];
};

private _success = {
    params ["_tskid", "_place", "_pos"];
    //NATO has won
    [_tskid, "FAILED", true] spawn BIS_fnc_taskSetState;
    format ["NATO has retaken %1", _place] remoteExec ["OT_fnc_notifyMinor", 0, false];

    isNil {
        server setVariable ["NATOabandoned", (server getVariable ["NATOabandoned", []]) - [_place], true];
    };

    // The attackers stay if somebody is near. Otherwise they are despawned and a new garrison moves in
    private _garrison = 8 + round (random 8);
    if ([_pos] call OT_fnc_inSpawnDistance) then {
        _garrison = {
            alive _x
                && { side _x isEqualTo blufor }
                && { isNull objectParent _x }
                && { (_x getVariable ["garrison", ""]) isEqualTo "HQ" }
        } count (_pos nearEntities ["CAManBase", 500]);
    };
    server setVariable [format ["garrison%1", _place], _garrison, true];

    if (_place in OT_allTowns) exitWith {
        // The police of the resistance is gone, and the town has not settled down yet
        server setVariable [format ["police%1", _place], 0, true];
        (format ["%1-police", _place]) setMarkerText "0";
        server setVariable [format ["NATOpatrolsent%1", _place], false];
        private _stability = server getVariable [format ["stability%1", _place], 0];
        [_place, 40 - _stability] call OT_fnc_stability;
    };

    format ["%1_restrict", _place] setMarkerAlpha 0.4;
    if (_place in OT_allComms) exitWith {
        _place setMarkerColor "ColorBLUFOR";
    };
    _place setMarkerType (["flag_NATO", "ot_HQ"] select (_place isEqualTo OT_NATO_HQ));
    if (_place isEqualTo "Chemical Plant") then {
        server setVariable ["reschems", 0, true];
    };
};

[_pos, _strength, _success, _fail, [_tskid, _place, _pos], _place, true] spawn OT_fnc_NATOQRF;
