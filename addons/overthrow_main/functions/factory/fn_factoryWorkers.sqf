/*
    Description:
    Hires or fires factory workers, from the factory screen.

    Parameters:
        _change: NUMBER - 1 to hire somebody, -1 to fire somebody

    Usage: [1] call OT_fnc_factoryWorkers;

    Returns: Nothing
*/

params ["_change"];

private _workers = (server getVariable ["Factoryemploy", 2]) + _change;
if (_workers < 0 || _workers > 20) exitWith {};
server setVariable ["Factoryemploy", _workers, true];

if (_change > 0) then {
    ["Factory"] remoteExec ["OT_fnc_createEmployee", 2];
} else {
    ["Factory"] remoteExec ["OT_fnc_deleteEmployee", 2];
};

[] call OT_fnc_factoryRefresh;
