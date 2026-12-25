/*
    Description:
    A player unties the prisoners, or takes over from somebody else. Has to run on the server.

    Parameters:
        _prisoner: OBJECT - One of the prisoners
        _player: OBJECT - Who they follow from now on

    Usage: [_prisoner, player] remoteExecCall ["OT_fnc_operationFreePrisoners", 2, false];

    Returns: Nothing
*/

params ["_prisoner", "_player"];

if (!isServer || { isNil "OT_operations" }) exitWith {};
private _idx = (values OT_operations) findIf { _prisoner in (_x getOrDefault ["prisoners", []]) };
if (_idx isEqualTo -1) exitWith {}; // It is over already
private _op = (values OT_operations) select _idx;

private _first = !(_op getOrDefault ["freed", false]);
_op set ["freed", true];
_op set ["escort", _player];
{
    if (_first) then {
        _x enableAI "ANIM";
        _x enableAI "MOVE";
        [_x, ""] remoteExec ["switchMove", 0, false];
        _x setUnitPos "UP";
    };
    _x setVariable ["OT_escort", _player, true];
    _x setVariable ["OT_orderPos", nil];
} forEach ((_op get "prisoners") select { alive _x });

// Walking in without a weapon is fine, walking out with their prisoners isn't
if (_player call OT_fnc_unitSeenNATO) then {
    [_player, false] remoteExec ["setCaptive", _player, false];
    [_player] call OT_fnc_revealToNATO;
};

if (_first) then {
    // Enough time to bring them back, even if the operation was about to end (in-game minutes)
    private _remainVar = format ["OT_jobRemain%1", _op get "id"];
    spawner setVariable [_remainVar, (spawner getVariable [_remainVar, 0]) max 480, true];
    "The prisoners are free, bring them to the safe house" remoteExec ["OT_fnc_notifyGood", 0, false];
} else {
    "The prisoners are following you" remoteExec ["OT_fnc_notifyMinor", _player, false];
};
[_player, _op get "destination", "Safe house", 30] remoteExec ["OT_fnc_givePlayerWaypoint", _player, false];
