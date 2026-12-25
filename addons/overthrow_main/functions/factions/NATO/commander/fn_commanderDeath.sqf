/*
    Description:
    The commander is dead: his order ends, NATO loses resources and needs time to send the next one,
    who starts with an empty file.

    Parameters:
        _killer: OBJECT - Who killed him

    Usage: [_killer] call OT_fnc_commanderDeath;

    Returns: Nothing
*/

params ["_killer"];

private _name = server getVariable ["commanderName", ""];
private _order = server getVariable ["commanderOrder", []];
private _diff = server getVariable ["OT_difficulty", 1];

server setVariable ["commanderPhase", 2, true];
server setVariable ["commanderOrder", [], true];
server setVariable ["commanderIntel", 0, true];
server setVariable ["commanderArea", []];
server setVariable ["commanderHabits", [0, 0, 0, 0]];
server setVariable ["commanderFile", [0, 0, 0, 0, 0]];
server setVariable ["commanderTimer", [5400, 3600, 2700] select _diff];
spawner setVariable ["commanderPostAttacked", false];

["commanderPostSite", server getVariable "commanderPost"] call OT_fnc_commanderRemoveSite;
if (_order isNotEqualTo []) then {
    ["commanderOrderSite", _order select 1] call OT_fnc_commanderRemoveSite;
};
[] call OT_fnc_commanderPublish;

// They are already below zero after a lost battle
private _resources = server getVariable ["NATOresources", 0];
if (_resources > 0) then {
    server setVariable ["NATOresources", (_resources - 1000) max 0, true];
};
server setVariable ["NATOresourceGain", 0, true];
{
    [_x, 5] call OT_fnc_support;
} forEach OT_allTowns;
[_killer, 5000] call OT_fnc_rewardMoney;
[_killer, 250] call OT_fnc_experience;
50 remoteExec ["OT_fnc_influence", 0, false];

format ["Colonel %1 is dead. NATO has lost its commander and the whole nation knows it", _name] remoteExec ["OT_fnc_notifyBig", 0, false];
format ["Colonel %1 is dead. +5 support in every town. NATO will need a while to send somebody else", _name] remoteExec ["OT_fnc_notifyGood", 0, false];
diag_log format ["Overthrow: Commander %1 was killed", _name];
