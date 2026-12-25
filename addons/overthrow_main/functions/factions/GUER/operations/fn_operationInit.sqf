/*
    Description:
    Starts the operations on the server: convoy ambushes, prisoner rescues and sabotage. Players ask
    a gun dealer or a faction representative for one, and once in a while one is offered to them.
    Can be limited or turned off with the "Operations" lobby setting. Has to be spawned.

    Running operations are kept in OT_operations on the server, the job ID is the key and a hashmap
    is the value. They are listed with the other jobs, and like those they are not saved.
    What every type uses:
        id: STRING
        type: STRING - "convoy", "rescue" or "sabotage"
        title: STRING, description: STRING - Shown in the job list
        pos: ARRAY - Where it happens, [x, y, 0]
        town: STRING - Closest town
        status: STRING - "active", "success" or "fail"
        spawned: BOOL - Were the soldiers and objects requested
        ready: BOOL - Is everything there
        objects: ARRAY - Everything to clean up afterwards
        markers: ARRAY - Names of map markers

    Usage: [] spawn OT_fnc_operationInit;

    Returns: Nothing
*/

if (!isServer || { !isNil "OT_operations" }) exitWith {};
OT_operations = createHashMap;
OT_operationCounter = 0;
OT_operationSearching = false;
OT_operationCooldowns = createHashMap;

if ((["ot_operations", 2] call BIS_fnc_getParamValue) isNotEqualTo 2) exitWith {};

waitUntil {
    sleep 5;
    !isNil "OT_NATOInitDone" && { !isNil "OT_economyLoadDone" };
};

private _nextOffer = time + 900;
while { true } do {
    sleep 30;
    private _players = (allPlayers - (entities "HeadlessClient_F")) select { alive _x };
    if (_players isEqualTo []) then {
        // Give them time to settle in
        _nextOffer = _nextOffer max (time + 600);
        continue;
    };
    if (time < _nextOffer) then { continue };
    // One is enough, and so is a battle
    if (count OT_operations > 0 || { (server getVariable ["NATOattacking", ""]) isNotEqualTo "" }) then {
        _nextOffer = time + 300;
        continue;
    };

    private _started = [selectRandom ["convoy", "rescue", "sabotage"], selectRandom _players] call OT_fnc_operationStart;
    _nextOffer = time + ([300, 1800 + random 900] select (_started isEqualTo ""));
};
