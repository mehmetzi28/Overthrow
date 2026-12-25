/*
    Description:
    Picks a random house, in a random town that can be reached over land, to deliver something to.

    Parameters:
        _startpos: ARRAY - Position the delivery starts from
        _exclude: STRING - Town that should not be picked

    Usage:
    [getPos player, "Georgetown"] call OT_fnc_getDeliveryDestination;

    Returns: ARRAY - [town name, position], or an empty array if there is no such town
*/

params ["_startpos", ["_exclude", ""]];

private _result = [];
{
    private _town = _x;
    private _posTown = server getVariable _town;
    if ([_posTown, _startpos] call OT_fnc_regionIsConnected) then {
        private _destination = [];
        private _building = [_posTown, OT_allHouses] call OT_fnc_getRandomBuilding;
        if (_building isEqualType objNull) then {
            private _positions = _building call BIS_fnc_buildingPositions;
            if (_positions isNotEqualTo []) then { _destination = selectRandom _positions };
        };
        if (_destination isEqualTo []) then {
            _destination = _posTown findEmptyPosition [5, 100, OT_civType_local];
        };
        if (_destination isNotEqualTo []) then { _result = [_town, _destination] };
    };
    if (_result isNotEqualTo []) exitWith {};
} forEach ((OT_allTowns - [_exclude]) call BIS_fnc_arrayShuffle);

_result;
