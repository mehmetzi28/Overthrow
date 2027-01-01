/*
    Description:
    Remembers what stops the factory, for its screen, and tells the players when that changes.

    Parameters:
        _problem: STRING - Empty if nothing is wrong

    Usage: ["Factory has no workers"] call OT_fnc_factoryProblem;

    Returns: Nothing
*/

params ["_problem"];

if (_problem isEqualTo (spawner getVariable ["GEURproduceerror", ""])) exitWith {};
spawner setVariable ["GEURproduceerror", _problem, true];
if (_problem isNotEqualTo "") then {
    _problem remoteExec ["OT_fnc_notifyMinor", 0, false];
};
