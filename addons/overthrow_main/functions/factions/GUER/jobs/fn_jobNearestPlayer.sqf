/*
    Description:
    Finds the player who is closest to a position, to pay for a job.

    Parameters:
        _pos: ARRAY or OBJECT
        _radius: NUMBER - How far away the player may be

    Usage: [_pos, 100] call OT_fnc_jobNearestPlayer;

    Returns: OBJECT - The player, objNull if nobody is near
*/

params ["_pos", "_radius"];

private _nearest = objNull;
{
    private _distance = _x distance2D _pos;
    if (alive _x && { _distance <= _radius }) then {
        _nearest = _x;
        _radius = _distance;
    };
} forEach (allPlayers - (entities "HeadlessClient_F"));
_nearest;
