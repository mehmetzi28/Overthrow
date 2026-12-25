/*
    Description:
    Spawns the soldiers and objects of an operation when it is time, then keeps track of it. Runs
    every 2 seconds on the server.

    Parameters:
        _id: STRING - ID of the operation

    Usage: [_id] call OT_fnc_operationUpdate;

    Returns: Nothing
*/

params ["_id"];

private _op = OT_operations get _id;
private _type = _op get "type";

if !(_op get "spawned") exitWith {
    private _go = if (_type isEqualTo "convoy") then {
        // The clock in the game can jump ahead, but also slow down
        (call OT_fnc_datestamp) >= (_op get "departure") || { time >= (_op get "latestDeparture") };
    } else {
        [_op get "pos"] call OT_fnc_inSpawnDistance;
    };
    if !(_go) exitWith {};
    _op set ["spawned", true];
    [_op] spawn (switch (_type) do {
        case "convoy": { OT_fnc_operationSpawnConvoy };
        case "rescue": { OT_fnc_operationSpawnRescue };
        default { OT_fnc_operationSpawnSabotage };
    });
};
if !(_op get "ready") exitWith {
    // It has no time limit in the job list, so don't wait forever if something went wrong
    if (_type isEqualTo "convoy" && { time > ((_op get "latestDeparture") + 300) }) then {
        _op set ["status", "fail"];
    };
};

switch (_type) do {
    case "convoy": { [_op] call OT_fnc_operationUpdateConvoy };
    case "rescue": { [_op] call OT_fnc_operationUpdateRescue };
    case "sabotage": {
        private _target = _op get "target";
        if (!alive _target || { damage _target > 0.95 }) then {
            _op set ["status", "success"];
        };
    };
};
