/*
    Description:
    Starts the NATO commander on the server: a named officer who keeps a file on how the resistance
    fights, answers its most used habit with an order and can be hunted down.
    Can be turned off with the "NATO Commander" lobby setting. Has to be spawned.

    Everything that has to survive a save is a variable on the server namespace:
        commanderPhase: NUMBER - 0 nobody was sent yet, 1 active, 2 killed, the next one is on the way
        commanderTimer: NUMBER - Seconds until the next one arrives, or until his next order
        commanderNumber: NUMBER - How many were sent so far
        commanderName: STRING
        commanderKills: NUMBER - Soldiers killed before the first one was sent
        commanderHabits: ARRAY - Recent kills at [night, long range, vehicles, towns]
        commanderFile: ARRAY - All kills since the last one died, [night, range, vehicles, towns, total]
        commanderLastPos: ARRAY - Where the resistance killed a soldier last
        commanderPost: ARRAY - Position of his command post
        commanderGuards: NUMBER - Guards left at the command post
        commanderIntel: NUMBER - Captured orders that count towards finding him, 0 to 3
        commanderArea: ARRAY - Center of the search area on the map
        commanderOrder: ARRAY - [type, position, town, men, seconds left], empty without an order
        commanderLastOrder: NUMBER - Type of his last order, -1 if there was none

    Usage: [] spawn OT_fnc_commanderInit;

    Returns: Nothing
*/

if !(isServer) exitWith {};
if ((["ot_commander", 1] call BIS_fnc_getParamValue) isEqualTo 0) exitWith {};

waitUntil {
    sleep 1;
    !isNil "OT_NATOInitDone" && { !isNil "OT_economyLoadDone" };
};

OT_commanderActive = true;

if ((server getVariable ["commanderPhase", 0]) isEqualTo 1) then {
    ["commanderPostSite", server getVariable "commanderPost", OT_fnc_commanderSpawnPost, []] call OT_fnc_commanderAddSite;

    private _order = server getVariable ["commanderOrder", []];
    if (_order isNotEqualTo []) then {
        _order params ["_type", "_pos", "_town"];
        ["commanderOrderSite", _pos, OT_fnc_commanderSpawnOrder, [_type, _pos, _town]] call OT_fnc_commanderAddSite;
    };
};
[] call OT_fnc_commanderPublish;

while { true } do {
    sleep 10;
    [] call OT_fnc_commanderLoop;
};
