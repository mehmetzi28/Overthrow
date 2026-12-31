/*
    Description:
    Moves the waypoint of the players who follow this job, or removes it when the job is over.

    Parameters:
        _id: STRING - ID of the job
        _pos: ARRAY - Where to go, empty if the job is over

    Usage: [_id, _pos] remoteExec ["OT_fnc_jobTrack", 0, false];

    Returns: Nothing
*/

params ["_id", ["_pos", []]];

if (!hasInterface || { (missionNamespace getVariable ["OT_trackedJob", ""]) isNotEqualTo _id }) exitWith {};

if (_pos isEqualTo []) exitWith {
    OT_trackedJob = "";
    // The player may have picked another waypoint in the meantime
    if (!isNil "OT_missionMarker" && { OT_missionMarker isEqualTo (missionNamespace getVariable ["OT_trackedJobPos", []]) }) then {
        call OT_fnc_clearPlayerWaypoint;
    };
};

// Nor should a job take away a waypoint that the player has picked since
if (!isNil "OT_missionMarker" && { OT_missionMarker isNotEqualTo (missionNamespace getVariable ["OT_trackedJobPos", []]) }) exitWith {
    OT_trackedJob = "";
};

private _title = missionNamespace getVariable ["OT_trackedJobTitle", ""];
OT_trackedJobPos = _pos;
[player, _pos, _title] call OT_fnc_givePlayerWaypoint;
