/*
    Description:
    Writes a distance the way a person would read it.

    Parameters:
        _distance: NUMBER - Meters

    Usage: [1234] call OT_fnc_jobDistanceText;

    Returns: STRING - "1.2 km" or "350 m"
*/

params ["_distance"];

if (_distance >= 1000) exitWith { format ["%1 km", (_distance / 1000) toFixed 1] };
format ["%1 m", (round (_distance / 10)) * 10];
