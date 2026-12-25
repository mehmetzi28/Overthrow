/*
    Description:
    Ends an operation: hands out the reward, removes the markers and cleans up once no player is
    near anymore.

    Parameters:
        _id: STRING - ID of the operation
        _success: BOOL - Was it a success

    Usage: [_id, true] call OT_fnc_operationEnd;

    Returns: Nothing
*/

params ["_id", "_success"];

private _op = OT_operations get _id;
OT_operations deleteAt _id;
private _type = _op get "type";
OT_operationCooldowns set [_type, time + 600];

{
    deleteMarker _x;
} forEach (_op get "markers");

private _town = _op get "town";
switch (_type) do {
    case "convoy": {
        private _stopped = count (_op getOrDefault ["stopped", []]);
        if (_success) then {
            [_op get "pos", 1500 * _stopped, _town, 5, 300 * _stopped, "Supply convoy stopped"] call OT_fnc_operationReward;
        } else {
            "The rest of the convoy got through" remoteExec ["OT_fnc_notifyMinor", 0, false];
        };
    };
    case "rescue": {
        if (_success) then {
            private _saved = { alive _x } count (_op get "prisoners");
            [_op get "destination", 1000 * _saved, _town, 5 * _saved, 0, "Prisoners rescued"] call OT_fnc_operationReward;
        } else {
            if (_op get "ready" && { (_op get "prisoners") findIf { alive _x } isEqualTo -1 }) then {
                [_town, -5, "The prisoners have died"] call OT_fnc_support;
            } else {
                "NATO has moved the prisoners somewhere else" remoteExec ["OT_fnc_notifyMinor", 0, false];
            };
        };
    };
    case "sabotage": {
        if (_success) then {
            [_op get "pos", 2500, _town, 5, 500, "NATO equipment destroyed"] call OT_fnc_operationReward;
            if !(_town in (server getVariable ["NATOabandoned", []])) then {
                [_town, -5] call OT_fnc_stability;
            };
        } else {
            "NATO has repaired its equipment and moved it away" remoteExec ["OT_fnc_notifyMinor", 0, false];
        };
    };
};

if !(_op get "spawned") exitWith {};
[_op] spawn {
    params ["_op"];
    private _timeout = time + 300;
    waitUntil {
        sleep 1;
        _op get "ready" || { time > _timeout };
    };
    {
        [
            _x,
            {
                params ["_object"];
                if (isNull _object || { _object call OT_fnc_hasOwner }) exitWith {};
                if (_object isKindOf "CAManBase") exitWith {
                    // Bodies can be looted, they are cleaned up with all the others
                    if (alive _object) then { [_object] call OT_fnc_cleanupUnit };
                };
                if (_object isKindOf "LandVehicle" || { _object isKindOf "Air" }) exitWith {
                    // Wrecks as well. Recruits may be waiting in a stolen truck
                    if (alive _object && { (crew _object) findIf { isPlayer _x || { (side group _x) isEqualTo independent } } isEqualTo -1 }) then {
                        [_object] call OT_fnc_cleanupVehicle;
                    };
                };
                deleteVehicle _object;
            },
            [_x]
        ] call OT_fnc_runWhenAway;
    } forEach (_op get "objects");
};
