/*
    Description:
    Ends the current order of the commander. Its men stay until no player is near them.

    Parameters:
        _broken: BOOL - Was it broken by the resistance

    Usage: [true] call OT_fnc_commanderEndOrder;

    Returns: Nothing
*/

params [["_broken", false]];

private _order = server getVariable ["commanderOrder", []];
if (_order isEqualTo []) exitWith {};
_order params ["", "_pos", "_town"];

server setVariable ["commanderOrder", [], true];
// He needs longer to recover from a broken order
server setVariable ["commanderTimer", [300, 900] select _broken];
["commanderOrderSite", _pos] call OT_fnc_commanderRemoveSite;
[] call OT_fnc_commanderPublish;

if (_broken) then {
    [_town, 5, "NATO order broken"] call OT_fnc_support;
} else {
    format ["The men that Colonel %1 sent to %2 have left", server getVariable ["commanderName", ""], _town] remoteExec ["OT_fnc_notifyMinor", 0, false];
};
