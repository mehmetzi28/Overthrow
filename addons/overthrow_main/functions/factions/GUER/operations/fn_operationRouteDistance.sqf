/*
    Description:
    Returns how far along a route a position is. The opposite of OT_fnc_operationRouteSlot.

    Parameters:
        _route: ARRAY - Positions along the route
        _pos: ARRAY - Position on or near the route

    Usage: [_route, getPosATL _vehicle] call OT_fnc_operationRouteDistance;

    Returns: NUMBER - Meters from the start of the route to the closest of its positions
*/

params ["_route", "_pos"];

private _length = 0;
private _closest = 1e39;
private _result = 0;
{
    if (_forEachIndex > 0) then { _length = _length + (_x distance2D (_route select (_forEachIndex - 1))) };
    private _distance = _x distance2D _pos;
    if (_distance < _closest) then {
        _closest = _distance;
        _result = _length;
    };
} forEach _route;
_result;
