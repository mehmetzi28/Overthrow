/*
    Description:
    Finds a random position on dry land, as close as possible to the given position.

    Parameters:
        _pos: ARRAY - Position to search around
        _radius: NUMBER - How far to search

    Usage:
    [_ferryPos, 500] call OT_fnc_getLandPosition;

    Returns: ARRAY - Position on land, or an empty array if there is none
*/

params ["_pos", ["_radius", 500]];

private _result = [];
for "_distance" from 10 to _radius step 15 do {
    private _land = [];
    for "_dir" from 0 to 345 step 15 do {
        private _p = _pos getPos [_distance, _dir];
        // Half a meter above the sea, so that waves don't reach it
        if (!surfaceIsWater _p && { (getTerrainHeightASL _p) > 0.5 }) then { _land pushBack _p };
    };
    if (_land isNotEqualTo []) exitWith {
        _result = selectRandom _land;
        private _empty = _result findEmptyPosition [0, 10, OT_civType_local];
        if (_empty isNotEqualTo [] && { !surfaceIsWater _empty }) then { _result = _empty };
    };
};

_result;
