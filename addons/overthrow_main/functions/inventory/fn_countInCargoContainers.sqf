// How many of an item are in the containers around a position
params ["_input", "_pos"];
private _total = 0;
{
    (getItemCargo _x) params ["_classes", "_amounts"];
    {
        if (_x == _input) then {
            _total = _total + (_amounts select _forEachIndex);
        };
    } forEach _classes;
} forEach (_pos nearObjects [OT_item_CargoContainer, 50]);
_total;
