/*
    Description:
    Lets the NATO commander think. Runs every 10 seconds on the server, in a scheduled environment.

    Parameters:
        -

    Usage: [] call OT_fnc_commanderLoop;

    Returns: Nothing
*/

if ((allPlayers - (entities "HeadlessClient_F")) isEqualTo []) exitWith {};

private _phase = server getVariable ["commanderPhase", 0];
private _diff = server getVariable ["OT_difficulty", 1];

// Nobody is in command
if (_phase isNotEqualTo 1) exitWith {
    private _timer = ((server getVariable ["commanderTimer", 0]) - 10) max 0;
    server setVariable ["commanderTimer", _timer];
    if (_timer > 0) exitWith {};
    if (_phase isEqualTo 0 && { (server getVariable ["commanderKills", 0]) < ([40, 25, 15] select _diff) }) exitWith {};
    if !([] call OT_fnc_commanderArrive) then {
        server setVariable ["commanderTimer", 120];
    };
};

// He leaves if his command post was attacked and the attackers let him get away
if ((spawner getVariable ["commanderPostAttacked", false]) && { !([server getVariable "commanderPost"] call OT_fnc_inSpawnDistance) }) then {
    [] call OT_fnc_commanderEscape;
};

private _order = server getVariable ["commanderOrder", []];
if (_order isEqualTo []) exitWith {
    // Without interruption, his death or a broken order set the timer as well
    private _ready = false;
    isNil {
        if ((server getVariable ["commanderPhase", 0]) isNotEqualTo 1) exitWith {};
        private _timer = ((server getVariable ["commanderTimer", 0]) - 10) max 0;
        server setVariable ["commanderTimer", _timer];
        _ready = _timer isEqualTo 0;
    };
    if !(_ready) exitWith {};
    // He waits for the outcome of a battle
    if ((server getVariable ["NATOattacking", ""]) isNotEqualTo "") exitWith {};
    if !([] call OT_fnc_commanderIssueOrder) then {
        isNil {
            if ((server getVariable ["commanderPhase", 0]) isEqualTo 1) then {
                server setVariable ["commanderTimer", 120];
            };
        };
    };
};

// Without interruption, or a kill in the meantime could be overwritten
isNil {
    _order = server getVariable ["commanderOrder", []];
    if (_order isEqualTo []) exitWith {};
    _order params ["_type", "_pos", "_town", "_men", "_left"];

    // A crackdown brings the town back under control, one percent every 10 minutes
    if (_type isEqualTo 3 && { _left > 0 } && { (_left % 600) isEqualTo 0 } && { !(_town in (server getVariable ["NATOabandoned", []])) }) then {
        [_town, 1] call OT_fnc_stability;
    };

    _left = (_left - 10) max 0;
    // The other players don't need to know the exact time
    server setVariable ["commanderOrder", [_type, _pos, _town, _men, _left]];
    if (_left isEqualTo 0 && { !([_pos] call OT_fnc_inSpawnDistance) }) then {
        [false] call OT_fnc_commanderEndOrder;
    };
};
