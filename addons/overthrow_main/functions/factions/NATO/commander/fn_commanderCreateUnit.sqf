/*
    Description:
    Creates a soldier that belongs to the commander.

    Parameters:
        _group: GROUP - Group to join
        _class: STRING - Class of the soldier
        _pos: ARRAY - Position
        _role: STRING - "leader" or "soldier" of an order, "guard" of the command post, "commander"
        _site: STRING - ID of the site

    Usage: [_group, OT_NATO_Unit_TeamLeader, _pos, "leader", _spawnid] call OT_fnc_commanderCreateUnit;

    Returns: OBJECT - The soldier
*/

params ["_group", "_class", "_pos", "_role", "_site"];

private _start = _pos findEmptyPosition [1, 40, _class];
if (_start isEqualTo []) then { _start = _pos };

private _unit = _group createUnit [_class, _start, [], 0, "NONE"];
[_unit] joinSilent _group;
_unit setVariable ["OT_commanderRole", [_role, _site]];
_unit setVariable ["VCOM_NOPATHING_Unit", true];
[_unit] call OT_fnc_initMilitary;
_unit setBehaviour "SAFE";
{
    _x addCuratorEditableObjects [[_unit], false];
} forEach allCurators;

_unit;
