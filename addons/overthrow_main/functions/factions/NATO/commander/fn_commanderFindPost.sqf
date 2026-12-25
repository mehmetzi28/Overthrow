/*
    Description:
    Finds a quiet place for the command post of the commander, a short way from a NATO base near the
    fighting.

    Parameters:
        -

    Usage: [] call OT_fnc_commanderFindPost;

    Returns: ARRAY - Position [x, y, 0], or an empty array if there is no suitable place
*/

private _abandoned = server getVariable ["NATOabandoned", []];
private _anchor = server getVariable ["commanderLastPos", OT_centerPos];

private _candidates = (OT_NATOobjectives select { !((_x select 1) in _abandoned) }) apply { _x select 0 };
if (_candidates isEqualTo []) then {
    _candidates = (OT_allTowns - _abandoned) apply { server getVariable _x };
};
_candidates = _candidates apply { [_x distance2D _anchor, _x] };
_candidates sort true;
_candidates = (_candidates select [0, 6]) call BIS_fnc_arrayShuffle;

private _avoid = (OT_NATOobjectives + OT_NATOcomms + (server getVariable ["bases", []]) + (server getVariable ["NATOfobs", []])) apply { _x select 0 };
private _result = [];

// Accept a place among trees if there is nothing better
{
    private _maxTrees = _x;
    {
        private _near = _x select 1;
        for "_i" from 1 to 15 do {
            private _p = _near getPos [700 + random 900, random 360];
            _p set [2, 0];
            if (
                !surfaceIsWater _p
                    && { (getTerrainHeightASL _p) > 2 }
                    && { ((surfaceNormal _p) select 2) > 0.97 }
                    && { (_avoid findIf { (_x distance2D _p) < 500 }) isEqualTo -1 }
                    && { ((server getVariable (_p call OT_fnc_nearestTown)) distance2D _p) > 500 }
                    && { !([_p] call OT_fnc_inSpawnDistance) }
                    && { (_p nearRoads 30) isEqualTo [] }
                    && { (nearestTerrainObjects [_p, ["HOUSE", "BUILDING", "ROCK", "ROCKS"], 40, false, true]) isEqualTo [] }
                    && { count (nearestTerrainObjects [_p, ["TREE", "SMALL TREE"], 12, false, true]) <= _maxTrees }
            ) exitWith { _result = _p };
        };
        if (_result isNotEqualTo []) exitWith {};
        sleep 0.05;
    } forEach _candidates;
    if (_result isNotEqualTo []) exitWith {};
} forEach [1, 5, 1000];

_result;
