/*
    Description:
    Finds a route for a convoy that passes close to a position, by following connected roads. Arma's
    own calculatePath only returns the first part of a long route.

    Parameters:
        _anchor: ARRAY - Position to pass

    Usage: [_anchor] call OT_fnc_operationFindRoute;

    Returns: ARRAY - Positions along the route, or an empty array if there is none
*/

params ["_anchor"];

private _region = _anchor call OT_fnc_getRegion;
private _players = allPlayers - (entities "HeadlessClient_F");
private _result = [];

for "_i" from 1 to 12 do {
    private _pos = _anchor getPos [1000 + random 900, random 360];
    private _first = [_pos, 200] call BIS_fnc_nearestRoad;
    if (isNull _first) then { continue };
    private _firstPos = getPosATL _first;
    if (surfaceIsWater _firstPos || { !([_firstPos, _region] call OT_fnc_regionIsConnected) }) then { continue };
    if ((_players findIf { (_x distance2D _firstPos) < 800 }) isNotEqualTo -1) then { continue };

    // Every road that can be reached, with where it was reached from and how long the way is
    private _nodes = [[_first, -1, 0]];
    private _seen = createHashMapFromArray [[str (getPosWorld _first), true]];
    private _ends = [];
    private _current = 0;
    while { _current < count _nodes && { _current < 4000 } } do {
        (_nodes select _current) params ["_road", "", "_length"];
        if (_length > 2000 && { (_road distance2D _first) > 1200 }) then { _ends pushBack _current };
        if (_length < 3500) then {
            {
                private _key = str (getPosWorld _x);
                if !(_key in _seen) then {
                    _seen set [_key, true];
                    (getRoadInfo _x) params ["_mapType", "", "_isPedestrian"];
                    if (!_isPedestrian && { !(_mapType in ["TRAIL", "HIDE"]) }) then {
                        _nodes pushBack [_x, _current, _length + (_x distance2D _road)];
                    };
                };
            } forEach (roadsConnectedTo _road);
        };
        _current = _current + 1;
    };

    // The middle should be in the countryside, not far from the player
    private _bestScore = 1500;
    {
        private _path = [];
        private _node = _x;
        while { _node isNotEqualTo -1 } do {
            (_nodes select _node) params ["_road", "_previous"];
            private _p = getPosATL _road;
            _path pushBack [_p select 0, _p select 1, 0];
            _node = _previous;
        };
        reverse _path;
        private _middle = _path select floor (count _path / 2);
        private _score = abs ((_middle distance2D _anchor) - 600);
        if (((server getVariable (_middle call OT_fnc_nearestTown)) distance2D _middle) < 300) then { _score = _score + 700 };
        if (_score < _bestScore) then {
            _bestScore = _score;
            _result = _path;
        };
    } forEach ((_ends call BIS_fnc_arrayShuffle) select [0, 15]);

    if (_result isNotEqualTo []) exitWith {};
    sleep 0.05;
};

_result;
