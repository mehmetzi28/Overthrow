/*
    Description:
    Hands over the papers of a dead leader. The search area for the commander gets smaller with
    each of the first three. Has to run on the server.

    Parameters:
        _body: OBJECT - The dead leader
        _player: OBJECT - Who took them

    Usage: [_body, player] remoteExecCall ["OT_fnc_commanderTakeOrders", 2, false];

    Returns: Nothing
*/

params ["_body", "_player"];

if !(isServer) exitWith {};
private _number = _body getVariable ["OT_commanderPapers", 0];
if (_number isEqualTo 0) exitWith {}; // Somebody was faster
_body setVariable ["OT_commanderPapers", 0, true];

if ((server getVariable ["commanderPhase", 0]) isNotEqualTo 1 || { _number isNotEqualTo (server getVariable ["commanderNumber", 0]) }) exitWith {
    "These papers are out of date" remoteExec ["OT_fnc_notifyMinor", _player, false];
};

[500, "Captured orders"] remoteExec ["OT_fnc_money", _player, false];

private _intel = server getVariable ["commanderIntel", 0];
if (_intel >= 3) exitWith {};
_intel = _intel + 1;
server setVariable ["commanderIntel", _intel, true];
server setVariable ["commanderArea", []];
[] call OT_fnc_commanderPublish;

private _text = [
    "The papers narrow down where Colonel %1 is hiding (%2 of 3). The search area on the map is smaller now",
    "The papers show where Colonel %1 is hiding. His command post is marked on the map"
] select (_intel isEqualTo 3);
format [_text, server getVariable ["commanderName", ""], _intel] remoteExec ["OT_fnc_notifyGood", 0, false];
