/*
    Description:
    Creates a NATO soldier for an operation.

    Parameters:
        _op: HASHMAP - Operation
        _group: GROUP - Group to join
        _pos: ARRAY - Position
        _radius: NUMBER - How far away from it he may stand (optional)

    Usage: [_op, _group, _pos, 10] call OT_fnc_operationCreateGuard;

    Returns: OBJECT - The soldier
*/

params ["_op", "_group", "_pos", ["_radius", 5]];

private _classes = [OT_NATO_Units_LevelOne, OT_NATO_Units_LevelTwo] select ((server getVariable ["OT_difficulty", 1]) > 1);
private _unit = _group createUnit [selectRandom _classes, _pos getPos [random _radius, random 360], [], 2, "NONE"];
[_unit] joinSilent _group;
[_op, _unit] call OT_fnc_operationInitSoldier;
_unit;
