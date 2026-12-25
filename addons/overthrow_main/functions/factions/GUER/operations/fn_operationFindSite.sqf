/*
    Description:
    Finds flat and open ground for a small NATO camp, away from towns, bases and players.

    Parameters:
        _anchor: ARRAY - Position to search around

    Usage: [_anchor] call OT_fnc_operationFindSite;

    Returns: ARRAY - Position [x, y, 0], or an empty array if there is no suitable place
*/

params ["_anchor"];

private _region = _anchor call OT_fnc_getRegion;
private _abandoned = server getVariable ["NATOabandoned", []];
private _players = allPlayers - (entities "HeadlessClient_F");
private _avoid = (OT_NATOobjectives + OT_NATOcomms + (server getVariable ["bases", []]) + (server getVariable ["NATOfobs", []])) apply { _x select 0 };
_avoid append (OT_NATO_control apply { getMarkerPos _x });
_avoid append ((values OT_operations) apply { _x get "pos" });
// The NATO commander, if there is one
private _commander = server getVariable ["commanderPost", []];
if (_commander isNotEqualTo []) then { _avoid pushBack _commander };

private _result = [];
for "_i" from 1 to 150 do {
    // Look further away and accept trees if there is nothing better
    private _relaxed = _i > 80;
    private _pos = _anchor getPos [800 + random ([1500, 3000] select _relaxed), random 360];
    _pos set [2, 0];
    if (
        !surfaceIsWater _pos
            && { (getTerrainHeightASL _pos) > 2 }
            && { ((surfaceNormal _pos) select 2) > 0.97 }
            && { [_pos, _region] call OT_fnc_regionIsConnected }
            && { (_avoid findIf { (_x distance2D _pos) < 500 }) isEqualTo -1 }
            && { (_players findIf { (_x distance2D _pos) < 600 }) isEqualTo -1 }
            && {
                private _town = _pos call OT_fnc_nearestTown;
                ((server getVariable _town) distance2D _pos) > 350 && { _relaxed || { !(_town in _abandoned) } };
            }
            && { (_pos nearRoads 25) isEqualTo [] }
            && { (_pos nearRoads 250) isNotEqualTo [] }
            && { (nearestTerrainObjects [_pos, ["HOUSE", "BUILDING", "ROCK", "ROCKS"], 35, false, true]) isEqualTo [] }
            && { count (nearestTerrainObjects [_pos, ["TREE", "SMALL TREE"], 15, false, true]) <= ([0, 6] select _relaxed) }
    ) exitWith { _result = _pos };
    if (_i % 10 isEqualTo 0) then { sleep 0.03 };
};

_result;
