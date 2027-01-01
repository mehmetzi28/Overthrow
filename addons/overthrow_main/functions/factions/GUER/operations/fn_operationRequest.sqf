/*
    Description:
    A player asks for an operation. Has to run on the server, in a scheduled environment.

    Parameters:
        _type: STRING - "convoy", "rescue" or "sabotage"
        _player: OBJECT - Who asked

    Usage: ["convoy", player] remoteExec ["OT_fnc_operationRequest", 2, false];

    Returns: Nothing
*/

params ["_type", "_player"];

if (!isServer || { isNil "OT_operations" }) exitWith {};
if ((["ot_operations", 2] call BIS_fnc_getParamValue) isEqualTo 0) exitWith {};

private _problem = [_type, _player] call OT_fnc_operationStart;
if (_problem isNotEqualTo "") then {
    _problem remoteExec ["OT_fnc_notifyMinor", _player, false];
} else {
    // Whoever asked for it wants to see where it is
    private _jobs = (spawner getVariable ["OT_activeJobs", []]) select {
        private _op = OT_operations getOrDefault [_x select 0, createHashMap];
        (_op getOrDefault ["type", ""]) isEqualTo _type;
    };
    if (_jobs isNotEqualTo []) then {
        (_jobs select 0) params ["_id", "_job"];
        [_id, _job] remoteExec ["OT_fnc_jobFollow", _player, false];
    };
};
