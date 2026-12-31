/*
    Description:
    Finds a dry, open and fairly flat place near a position, that can be reached from there and isn't
    next to a road. Doesn't sleep, so it can be used while a job is being offered.

    Parameters:
        _center: ARRAY - Position to search around
        _min: NUMBER - Smallest distance
        _max: NUMBER - Largest distance
        _space: NUMBER - Radius without trees, rocks and buildings (optional)
        _nearNATO: BOOL - Can it be close to a NATO base (optional)

    Usage: [getPos player, 600, 1500] call OT_fnc_jobFindSpot;

    Returns: ARRAY - Position [x, y, 0], or an empty array if there is no such place
*/

params ["_center", "_min", "_max", ["_space", 6], ["_nearNATO", false]];

private _avoid = [];
if !(_nearNATO) then {
    _avoid = ((server getVariable ["NATOobjectives", []]) + (server getVariable ["NATOcomms", []])) apply { _x select 0 };
};

private _result = [];
for "_i" from 1 to 80 do {
    private _pos = _center getPos [_min + random (_max - _min), random 360];
    _pos set [2, 0];
    if (
        !surfaceIsWater _pos
            && { (getTerrainHeightASL _pos) > 2 }
            && { ((surfaceNormal _pos) select 2) > 0.94 }
            && { [_center, _pos] call OT_fnc_regionIsConnected }
            && { (_avoid findIf { (_x distance2D _pos) < 500 }) isEqualTo -1 }
            && { (_pos nearRoads 15) isEqualTo [] }
            && { (nearestTerrainObjects [_pos, ["HOUSE", "BUILDING", "ROCK", "ROCKS", "TREE", "SMALL TREE", "WALL", "FENCE"], _space, false, true]) isEqualTo [] }
    ) exitWith { _result = _pos };
};

_result;
