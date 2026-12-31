/*
    Description:
    Tells all players how far a job is, and where to go next if that has changed. Can be called as
    often as needed, it only does something when there is news.

    Parameters:
        _id: STRING - ID of the job
        _progress: STRING - What to do now, or how much is done
        _pos: ARRAY - Where to go next (optional, stays the same if empty)
        _radius: NUMBER - Size of the area to search, drawn as a circle on the map (optional)

    Usage: [_id, "Take the car back to Kavala", _pos] call OT_fnc_jobUpdate;

    Returns: Nothing
*/

params ["_id", "_progress", ["_pos", []], ["_radius", 0]];

private _var = format ["OT_jobProgress%1", _id];
if ((spawner getVariable [_var, ""]) isNotEqualTo _progress) then {
    spawner setVariable [_var, _progress, true];
};

if (_pos isEqualTo []) exitWith {};
_var = format ["OT_jobRadius%1", _id];
if ((spawner getVariable [_var, 0]) isNotEqualTo _radius) then {
    spawner setVariable [_var, _radius, true];
};
_var = format ["OT_jobPos%1", _id];
if ((spawner getVariable [_var, []]) isNotEqualTo _pos) then {
    spawner setVariable [_var, _pos, true];
    [_id, _pos] remoteExec ["OT_fnc_jobTrack", 0, false];
};
