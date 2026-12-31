/*
    Description:
    Lets players do something with an object of a job by holding the action key. When it is done the
    object gets the variables OT_jobDone and OT_jobDoneBy. Has to run on every machine.

    Parameters:
        _object: OBJECT
        _title: STRING - What the player can do
        _seconds: NUMBER - How long it takes
        _risky: BOOL - Does NATO recognise a player who is seen doing it (optional)

    Usage: [_box, "Pick up the shipment", 6] remoteExec ["OT_fnc_jobAddAction", 0, _box];

    Returns: Nothing
*/

params ["_object", "_title", "_seconds", ["_risky", false]];

if (!hasInterface || { isNull _object }) exitWith {};

[
    _object,
    _title,
    "\a3\ui_f\data\IGUI\Cfg\holdActions\holdAction_search_ca.paa",
    "\a3\ui_f\data\IGUI\Cfg\holdActions\holdAction_search_ca.paa",
    "(_this distance _target) < 4 && { isNull objectParent _this } && { !(_target getVariable ['OT_jobDone', false]) }",
    "(_caller distance _target) < 4 && { !(_target getVariable ['OT_jobDone', false]) }",
    {},
    {},
    {
        params ["_target", "_caller", "", "_arguments"];
        _arguments params ["_risky"];
        _target setVariable ["OT_jobDoneBy", _caller, true];
        _target setVariable ["OT_jobDone", true, true];
        if (_risky && { _caller call OT_fnc_unitSeenNATO }) then {
            _caller setCaptive false;
        };
    },
    {},
    [_risky],
    _seconds,
    20,
    true,
    false
] call BIS_fnc_holdActionAdd;
