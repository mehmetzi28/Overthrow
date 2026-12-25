/*
    Description:
    Writes down how the resistance killed a NATO soldier. Called by the death handler.

    Parameters:
        _victim: OBJECT - The dead soldier
        _killer: OBJECT - Who killed him

    Usage: [_me, _killer] call OT_fnc_commanderTrackKill;

    Returns: Nothing
*/

params ["_victim", "_killer"];

if (!isServer || { isNil "OT_commanderActive" }) exitWith {};
if (isNull _killer || { !(_victim isKindOf "CAManBase") }) exitWith {};
if ((side group _victim) isNotEqualTo blufor) exitWith {};
if (!(isPlayer _killer) && { (side group _killer) isNotEqualTo independent }) exitWith {};

private _pos = getPosATL _victim;
_pos set [2, 0];
server setVariable ["commanderLastPos", _pos];

private _fnc_inVehicle = {
    params ["_unit"];
    private _vehicle = objectParent _unit;
    !isNull _vehicle && { !(_vehicle isKindOf "StaticWeapon") };
};

private _marks = [
    sunOrMoon < 0.5,
    (_victim distance _killer) > 300,
    ([_victim] call _fnc_inVehicle) || { [_killer] call _fnc_inVehicle },
    ((server getVariable [_pos call OT_fnc_nearestTown, [0, 0, 0]]) distance2D _pos) < 400
] apply { [0, 1] select _x };

private _habits = +(server getVariable ["commanderHabits", [0, 0, 0, 0]]);
private _file = +(server getVariable ["commanderFile", [0, 0, 0, 0, 0]]);
{
    _habits set [_forEachIndex, (_habits select _forEachIndex) + _x];
    _file set [_forEachIndex, (_file select _forEachIndex) + _x];
} forEach _marks;
_file set [4, (_file select 4) + 1];
server setVariable ["commanderHabits", _habits];
server setVariable ["commanderFile", _file];

if ((server getVariable ["commanderPhase", 0]) isEqualTo 0) then {
    server setVariable ["commanderKills", (server getVariable ["commanderKills", 0]) + 1];
};
