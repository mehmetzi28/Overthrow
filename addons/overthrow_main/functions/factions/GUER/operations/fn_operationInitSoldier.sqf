/*
    Description:
    Prepares a NATO soldier that belongs to an operation, he counts like one from a base.
    His garrison is not "HQ", because a finished battle sends everybody from HQ home.

    Parameters:
        _op: HASHMAP - Operation
        _unit: OBJECT - The soldier

    Usage: [_op, _unit] call OT_fnc_operationInitSoldier;

    Returns: Nothing
*/

params ["_op", "_unit"];

_unit setVariable ["garrison", "OPERATION", false];
[_unit] call OT_fnc_initMilitary;
_unit setBehaviour "SAFE";
(_op get "objects") pushBack _unit;
{
    _x addCuratorEditableObjects [[_unit], false];
} forEach allCurators;
