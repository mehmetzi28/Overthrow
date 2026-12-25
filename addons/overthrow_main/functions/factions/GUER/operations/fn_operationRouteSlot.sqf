/*
    Description:
    Returns the place on a route that is a certain distance from its start.

    Parameters:
        _route: ARRAY - Positions along the route
        _distance: NUMBER - Meters from the start

    Usage: [_route, 40] call OT_fnc_operationRouteSlot;

    Returns: ARRAY - [position, direction of travel]
*/

params ["_route", "_distance"];

private _last = count _route - 1;
private _result = [_route select _last, (_route select (_last - 1)) getDir (_route select _last)];
for "_i" from 0 to (_last - 1) do {
    private _from = _route select _i;
    private _to = _route select (_i + 1);
    private _length = _from distance2D _to;
    if (_length > 0 && { _distance <= _length }) exitWith {
        private _dir = _from getDir _to;
        _result = [_from getPos [_distance max 0, _dir], _dir];
    };
    _distance = _distance - _length;
};
_result;
