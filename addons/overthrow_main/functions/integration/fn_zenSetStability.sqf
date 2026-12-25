/*
    Description:
    Creates the dialog to change the stability of the nearest town.
    Parameters:
        _position: ARRAY - The position the module was placed
    Usage:
    [_position] call OT_zenSetStability;
    Returns: BOOL - Dialog created
*/

params ["_position"];

private _nearestTown = _position call OT_fnc_nearestTown;
private _stability = server getVariable [format ["stability%1", _nearestTown], 100];

[
    format ["Set Town Stability: %1", _nearestTown],
    [
        [
            "SLIDER:PERCENT",
            "Set this towns stability to:",
            [0, 1, _stability / 100],
            true
        ]
    ],
    {
        params ["_result", "_args"];
        _args params ["_town"];
        private _current = server getVariable [format ["stability%1", _town], 100];
        // Goes through the normal function so the map markers follow, on every machine
        [_town, round ((_result # 0) * 100) - _current] remoteExec ["OT_fnc_stability", 2, false];
    },
    {},
    [_nearestTown, _stability]
] call zen_dialog_fnc_create;
