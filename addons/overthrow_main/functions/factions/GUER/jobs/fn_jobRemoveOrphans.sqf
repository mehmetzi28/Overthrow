/*
    Description:
    Ends the jobs of players who have left. A job runs on the machine of whoever accepted it, so
    nobody else could finish it and it would block the list. Runs on the server.

    Parameters:
        -

    Usage: [] call OT_fnc_jobRemoveOrphans;

    Returns: Nothing
*/

if !(isServer) exitWith {};

private _owners = allPlayers apply { owner _x };
private _active = spawner getVariable ["OT_activeJobs", []];
private _gone = _active select {
    private _runner = spawner getVariable [format ["OT_jobRunner%1", _x select 0], clientOwner];
    _runner isNotEqualTo clientOwner && { !(_runner in _owners) };
};
if (_gone isEqualTo []) exitWith {};

private _ids = spawner getVariable ["OT_activeJobIds", []];
{
    _x params ["_id", "_job"];
    _active deleteAt (_active findIf { (_x select 0) isEqualTo _id });
    _ids = _ids - [_id];
    format ["Job ended, the player who took it has left: %1", (_job select 0) select 0] remoteExec ["OT_fnc_notifyMinor", 0, false];
    [_id] remoteExec ["OT_fnc_jobTrack", 0, false];
    {
        if (!isNull _x) then { [_x] call OT_fnc_cleanup };
    } forEach (spawner getVariable [format ["OT_jobThings%1", _id], []]);
    [_id] call OT_fnc_jobReset;
} forEach _gone;
spawner setVariable ["OT_activeJobs", _active, true];
spawner setVariable ["OT_activeJobIds", _ids, true];
