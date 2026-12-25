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
};
