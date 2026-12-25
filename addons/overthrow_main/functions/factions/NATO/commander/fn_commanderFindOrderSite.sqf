/*
    Description:
    Finds a place where the men of an order can be deployed, in or near a town that NATO holds and
    close to where the resistance fought last.

    Parameters:
        _type: NUMBER - 0 night watch, 1 snipers, 2 roadblock, 3 crackdown

    Usage: [2] call OT_fnc_commanderFindOrderSite;

    Returns: ARRAY - [position, town], or an empty array if there is no suitable place
*/

params ["_type"];

private _anchor = server getVariable ["commanderLastPos", OT_centerPos];
private _towns = (OT_allTowns - (server getVariable ["NATOabandoned", []])) apply { [(server getVariable _x) distance2D _anchor, _x] };
_towns sort true;

private _bases = (server getVariable ["bases", []]) apply { _x select 0 };
private _players = allPlayers - (entities "HeadlessClient_F");

// Never right in front of a player or a camp of the resistance
private _fnc_isFree = {
    params ["_p"];
    !surfaceIsWater _p
        && { (_players findIf { (_x distance2D _p) < 600 }) isEqualTo -1 }
        && { (_bases findIf { (_x distance2D _p) < 400 }) isEqualTo -1 };
};

private _result = [];
{
    private _town = _x select 1;
    private _townPos = server getVariable _town;
    private _options = [];

    switch (_type) do {
        // Edge of the town
        case 0: {
            for "_i" from 1 to 10 do {
                _options pushBack (_townPos getPos [150 + random 200, random 360]);
            };
        };
        // Highest ground around the town
        case 1: {
            private _heights = [];
            for "_i" from 1 to 30 do {
                private _p = _townPos getPos [300 + random 400, random 360];
                _heights pushBack [getTerrainHeightASL _p, _p];
            };
            _heights sort false;
            _options = (_heights select [0, 10]) apply { _x select 1 };
        };
        // A road into the town
        case 2: {
            private _roads = (_townPos nearRoads 900) select { (_x distance2D _townPos) > 350 && { count (roadsConnectedTo _x) isEqualTo 2 } };
            _options = ((_roads call BIS_fnc_arrayShuffle) select [0, 10]) apply { getPosATL _x };
        };
        // The streets
        default {
            private _roads = (_townPos nearRoads 150) call BIS_fnc_arrayShuffle;
            _options = (_roads select [0, 5]) apply { getPosATL _x };
            _options pushBack _townPos;
        };
    };

    private _idx = _options findIf { [_x] call _fnc_isFree };
    if (_idx isNotEqualTo -1) exitWith {
        private _p = _options select _idx;
        _result = [[_p select 0, _p select 1, 0], _town];
    };
    sleep 0.05;
} forEach (_towns select [0, 5]);

_result;
