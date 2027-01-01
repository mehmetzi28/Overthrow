// The items can be spread over several containers
params ["_input", "_num", "_pos"];
if (_num <= 0) exitWith { true };
([_input, _pos] call OT_fnc_countInCargoContainers) >= (ceil _num);
