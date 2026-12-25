/*
    Description:
    Builds a small NATO camp and mans it. Half of the soldiers stay, the others walk around it.

    Parameters:
        _op: HASHMAP - Operation
        _layout: ARRAY - Objects as [class, distance, angle, direction]
        _extra: NUMBER - Additional soldiers (optional)

    Usage: [_op, _layout] call OT_fnc_operationSpawnCamp;

    Returns: Nothing
*/

params ["_op", "_layout", ["_extra", 0]];

private _pos = _op get "pos";
private _objects = _op get "objects";
{
    _x params ["_class", "_distance", "_angle", "_dir"];
    private _p = _pos getPos [_distance, _angle];
    private _object = createVehicle [_class, _p, [], 0, "CAN_COLLIDE"];
    _object setDir _dir;
    _object setPosATL [_p select 0, _p select 1, 0];
    _object setVectorUp (surfaceNormal _p);
    _objects pushBack _object;
    sleep 0.05;
} forEach _layout;

private _soldiers = 4 + ((server getVariable ["OT_difficulty", 1]) * 2) + _extra;
private _guards = createGroup [blufor, true];
private _patrol = createGroup [blufor, true];
{
    _x setVariable ["VCM_TOUGHSQUAD", true, true];
    _x setVariable ["VCM_NORESCUE", true, true];
} forEach [_guards, _patrol];

for "_i" from 1 to _soldiers do {
    if (_i % 2 isEqualTo 0) then {
        [_op, _patrol, _pos getPos [35, 0], 10] call OT_fnc_operationCreateGuard;
    } else {
        private _angle = random 360;
        private _unit = [_op, _guards, _pos getPos [13, _angle], 2] call OT_fnc_operationCreateGuard;
        _unit setDir _angle;
        // They look outwards until the first shot
        _unit disableAI "PATH";
        _unit addEventHandler [
            "FiredNear",
            {
                params ["_unit"];
                _unit enableAI "PATH";
            }
        ];
    };
    sleep 0.3;
};
[_patrol, _pos, 70, 5] call CBA_fnc_taskPatrol;
