/*
    Description:
    NATO decides on its turn if it tries to retake something from the resistance. Only one battle can
    go on at a time, and NATO rests after each of them. How often this happens depends on the
    difficulty and the "NATO Counter-Attacks" lobby setting.

    Parameters:
        -

    Usage: [] call OT_fnc_NATOstartCounterAttack;

    Returns: BOOL - Was a counter-attack started
*/

private _rate = (["ot_counterattacks", 100] call BIS_fnc_getParamValue) * 0.01;
if (_rate <= 0) exitWith { false };

if ((server getVariable ["NATOattacking", ""]) isNotEqualTo "") exitWith { false };
// A battle and an operation together would be too many soldiers
if (!isNil "OT_operations" && { count OT_operations > 0 }) exitWith { false };

// NATO rests for 60, 45 or 30 minutes after a battle, but only for 20 at the start of a session
private _diff = server getVariable ["OT_difficulty", 1];
private _lastAttack = server getVariable ["NATOlastattack", 0];
private _rest = if (_lastAttack isEqualTo 0) then { 1200 } else { ([3600, 2700, 1800] select _diff) / _rate };
if ((time - _lastAttack) < _rest) exitWith { false };

private _popControl = call OT_fnc_getControlledPopulation;
private _chance = [10, 20, 35] select _diff;
if (_popControl > 1000) then { _chance = _chance + 5 };
if (_popControl > 2000) then { _chance = _chance + 5 };
if ((random 100) >= (_chance * _rate)) exitWith { false };

private _target = [] call OT_fnc_NATOfindCounterTarget;
if (_target isEqualTo []) exitWith { false };
_target params ["_place", "_price"];

private _resources = server getVariable ["NATOresources", 2000];
private _cost = _price min _resources;
server setVariable ["NATOresources", _resources - _cost];
server setVariable ["NATOattacking", _place, true];
[_place, _cost] spawn OT_fnc_NATOCounterAttack;

true;
