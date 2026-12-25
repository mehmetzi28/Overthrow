/*
    Description:
    Moves the commander to a new command post after an attack that he survived. One of the captured
    papers becomes worthless. Has to run on the server, in a scheduled environment.

    Parameters:
        -

    Usage: [] call OT_fnc_commanderEscape;

    Returns: Nothing
*/

spawner setVariable ["commanderPostAttacked", false];

private _pos = [] call OT_fnc_commanderFindPost;
// Nowhere to go, he stays with the guards he has left
if (_pos isEqualTo []) exitWith {};

// The search takes a while and he could have been killed in the meantime
private _moved = false;
isNil {
    if ((server getVariable ["commanderPhase", 0]) isNotEqualTo 1) exitWith {};
    _moved = true;
    ["commanderPostSite", server getVariable "commanderPost"] call OT_fnc_commanderRemoveSite;

    private _diff = server getVariable ["OT_difficulty", 1];
    server setVariable ["commanderGuards", (6 + (server getVariable ["commanderNumber", 1]) + (_diff * 2)) min 14];
    server setVariable ["commanderPost", _pos];
    server setVariable ["commanderArea", []];
    server setVariable ["commanderIntel", ((server getVariable ["commanderIntel", 0]) - 1) max 0, true];
    ["commanderPostSite", _pos, OT_fnc_commanderSpawnPost, []] call OT_fnc_commanderAddSite;
};
if !(_moved) exitWith {};
[] call OT_fnc_commanderPublish;

format ["Colonel %1 got away and has set up a new command post", server getVariable ["commanderName", ""]] remoteExec ["OT_fnc_notifyBad", 0, false];
diag_log format ["Overthrow: Commander moved to %1", _pos];
