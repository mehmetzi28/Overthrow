/*
    Description:
    The commander reads his file and answers the most used habit of the resistance with an order.
    Every order costs NATO 200 resources, so he can't give one while NATO is broke.

    Parameters:
        -

    Usage: [] call OT_fnc_commanderIssueOrder;

    Returns: BOOL - Was an order issued
*/

private _resources = server getVariable ["NATOresources", 2000];
if (_resources < 200) exitWith { false };

// The search takes a while, so the file and the resources are read again before they are changed
private _habits = +(server getVariable ["commanderHabits", [0, 0, 0, 0]]);
private _last = server getVariable ["commanderLastOrder", -1];

// Most used habit first. Repeating himself is less attractive.
private _ranking = [];
{
    private _weight = _x;
    if (_forEachIndex isEqualTo _last) then { _weight = _weight * 0.6 };
    _ranking pushBack [_weight, random 1, _forEachIndex];
} forEach _habits;
_ranking sort false;

private _type = -1;
private _site = [];
{
    _type = _x select 2;
    _site = [_type] call OT_fnc_commanderFindOrderSite;
    if (_site isNotEqualTo []) exitWith {};
} forEach _ranking;
if (_site isEqualTo []) exitWith { false };

_site params ["_pos", "_town"];

// He could have been killed during the search. Without interruption, or a kill could be lost
private _issued = false;
isNil {
    _resources = server getVariable ["NATOresources", 2000];
    if (_resources < 200) exitWith {};
    if ((server getVariable ["commanderPhase", 0]) isNotEqualTo 1) exitWith {};
    if ((server getVariable ["commanderOrder", []]) isNotEqualTo []) exitWith {};
    _issued = true;
    _habits = +(server getVariable ["commanderHabits", [0, 0, 0, 0]]);
    private _men = ([6, 4, 6, 8] select _type) + ([0, 0, 2] select (server getVariable ["OT_difficulty", 1]));

    server setVariable ["NATOresources", _resources - 200];
    // He mostly cares about what happened recently, so changing tactics changes his orders
    server setVariable ["commanderHabits", _habits apply { _x * 0.5 }];
    server setVariable ["commanderLastOrder", _type];
    server setVariable ["commanderOrder", [_type, _pos, _town, _men, 5400], true];

    ["commanderOrderSite", _pos, OT_fnc_commanderSpawnOrder, [_type, _pos, _town]] call OT_fnc_commanderAddSite;
};
if !(_issued) exitWith { false };
[] call OT_fnc_commanderPublish;

private _text = [
    "Your night attacks were noticed. Colonel %1 has ordered a night watch near %2",
    "Your long shots were noticed. Colonel %1 has sent snipers to %2",
    "Your attacks with and on vehicles were noticed. Colonel %1 has ordered a roadblock near %2",
    "Your attacks in towns were noticed. Colonel %1 has ordered a crackdown in %2"
] select _type;
format [_text, server getVariable ["commanderName", ""], _town] remoteExec ["OT_fnc_notifyMinor", 0, false];
diag_log format ["Overthrow: Commander issued order %1 at %2 near %3, file %4", _type, _pos, _town, _habits];

true;
