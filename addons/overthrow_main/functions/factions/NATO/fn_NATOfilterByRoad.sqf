/*
    Description:
    Finds out from which bases trucks can drive to a position without a big detour. AI drivers get
    lost or stuck without a proper road, so troops from the other bases should come by air. Has to
    be called from a scheduled script, it looks at thousands of roads.

    Parameters:
        _pos: ARRAY - Where the trucks have to go
        _bases: ARRAY - Bases as in OT_objectiveData

    Usage: [_pos, _ground] call OT_fnc_NATOfilterByRoad;

    Returns: ARRAY - The bases that can be used, in the same order
*/

params ["_pos", "_bases"];

private _first = [_pos, 300] call BIS_fnc_nearestRoad;
if (isNull _first || { _bases isEqualTo [] }) exitWith { [] };

// Follow all roads away from the position until they have passed every base
private _found = [];
private _nodes = [[_first, 0]];
private _seen = createHashMapFromArray [[str (getPosWorld _first), true]];
private _current = 0;
while { _current < count _nodes && { _current < 8000 } && { count _found < count _bases } } do {
    (_nodes select _current) params ["_road", "_length"];
    {
        private _direct = (_x select 0) distance2D _pos;
        if ((_x select 0) distance2D _road < 300 && { _length < (_direct * 2 + 500) }) then { _found pushBackUnique _x };
    } forEach _bases;
    if (_length < 9000) then {
        {
            private _key = str (getPosWorld _x);
            if !(_key in _seen) then {
                _seen set [_key, true];
                (getRoadInfo _x) params ["_mapType", "", "_isPedestrian"];
                if (!_isPedestrian && { !(_mapType in ["TRAIL", "HIDE"]) }) then {
                    _nodes pushBack [_x, _length + (_x distance2D _road)];
                };
            };
        } forEach (roadsConnectedTo _road);
    };
    _current = _current + 1;
};

_bases select { _x in _found };
