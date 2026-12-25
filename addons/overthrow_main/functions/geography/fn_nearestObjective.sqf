private _pos = _this;
private _closest = [];
private _shortest = 1e39;
{
    private _dis = (_x select 0) distance2D _pos;
    if (_dis < _shortest) then {
        _shortest = _dis;
        _closest = _x;
    };
} forEach ((server getVariable ["NATOobjectives", []]) + (server getVariable ["NATOcomms", []]));
// Callers check for nil if there are no objectives
if (_closest isEqualTo []) exitWith {};
_closest;
