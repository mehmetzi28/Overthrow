// The items can be spread over several containers. Takes nothing if there aren't enough
params ["_input", "_num", "_pos"];
if (_num <= 0) exitWith { true };
_num = ceil _num;
if !([_input, _num, _pos] call OT_fnc_hasFromCargoContainers) exitWith { false };
{
    private _container = _x;
    (getItemCargo _container) params ["_classes", "_amounts"];
    {
        if (_x == _input && _num > 0) then {
            private _taken = _num min (_amounts select _forEachIndex);
            [_container, _x, _taken] call CBA_fnc_removeItemCargo;
            _num = _num - _taken;
        };
    } forEach _classes;
    if (_num <= 0) exitWith {};
} forEach (_pos nearObjects [OT_item_CargoContainer, 50]);
true;
