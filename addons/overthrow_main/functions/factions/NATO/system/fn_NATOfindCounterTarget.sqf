/*
    Description:
    Picks a town, base, airfield or radio tower held by the resistance for NATO to retake. More
    valuable places are picked more often, and not the same one twice in a row if there is another.

    Towns with less than 100 people are left alone. NATO gives those up without a fight as well.

    Parameters:
        -

    Usage: [] call OT_fnc_NATOfindCounterTarget;

    Returns: ARRAY - [name, price], or an empty array if there is nothing NATO can reach or afford
*/

private _abandoned = server getVariable ["NATOabandoned", []];
private _resources = server getVariable ["NATOresources", 2000];
private _popControl = call OT_fnc_getControlledPopulation;

// The same prices NATO pays to defend them
private _phase = parseNumber (_popControl > 1000) + parseNumber (_popControl > 2000);
private _townMultiplier = [3, 4, 5] select _phase;
private _baseMultiplier = [1, 2, 4] select _phase;

private _targets = [];
{
    private _population = server getVariable [format ["population%1", _x], 0];
    if (_x in _abandoned && { _population >= 100 }) then {
        _targets pushBack [_x, _population * _townMultiplier];
    };
} forEach OT_allTowns;
{
    // Radio towers have no value of their own
    _x params ["", "_name", ["_worth", 300, [0]]];
    if (_name in _abandoned) then {
        _targets pushBack [_name, _worth * _baseMultiplier];
    };
} forEach (OT_objectiveData + OT_airportData + OT_NATOcomms);

_targets = _targets apply { [_x select 0, (_x select 1) min 2500] };

// An expensive place can be attacked with less, but not with next to nothing
_targets = _targets select { _resources >= ((_x select 1) min 1000) };

private _last = server getVariable ["NATOlastcounter", ""];
if (count _targets > 1) then {
    _targets = _targets select { (_x select 0) isNotEqualTo _last };
};

private _result = [];
while { _targets isNotEqualTo [] } do {
    private _weighted = [];
    { _weighted append [_x, _x select 1] } forEach _targets;
    private _target = selectRandomWeighted _weighted;

    // NATO needs a base to come from
    ([server getVariable (_target select 0)] call OT_fnc_NATOGetAttackVectors) params ["_ground", "_air"];
    if (_ground isNotEqualTo [] || { _air isNotEqualTo [] }) exitWith { _result = _target };
    _targets = _targets select { (_x select 0) isNotEqualTo (_target select 0) };
};

_result;
