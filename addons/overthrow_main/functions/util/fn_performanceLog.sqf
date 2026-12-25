/*
    Description:
    Writes a line about the frame rate and what the game is busy with to the log file (.rpt) of this
    machine every 30 seconds. Used to compare the performance of two versions or settings.
    Can be turned off with the "Performance Log" lobby setting.

    Parameters:
        -

    Usage: [] call OT_fnc_performanceLog;

    Returns: Nothing
*/

if (!isNil "OT_performanceLogHandle") exitWith {};
if ((["ot_performancelog", 1] call BIS_fnc_getParamValue) isEqualTo 0) exitWith {};

OT_performanceLogHandle = [
    {
        params ["_args"];
        _args params ["_windowStart", "_lastFrame", "_frames", "_slowest"];

        private _now = diag_tickTime;
        _frames = _frames + 1;
        _slowest = _slowest max (_now - _lastFrame);

        private _elapsed = _now - _windowStart;
        if (_elapsed < 30) exitWith {
            _args set [1, _now];
            _args set [2, _frames];
            _args set [3, _slowest];
        };

        private _units = allUnits;
        private _town = "";
        if (hasInterface && { !isNull player } && { !isNil "OT_townData" }) then {
            _town = player call OT_fnc_nearestTown;
        };
        private _battle = "";
        if (!isNil "server") then {
            _battle = server getVariable ["NATOattacking", ""];
        };

        diag_log format [
            "Overthrow performance: %1 fps, slowest frame %2 ms, %3 units (%4 run here, %5 frozen), %6 NATO, %7 resistance, %8 civilians, %9 gang, %10 groups, %11 vehicles, %12 dead, scripts %13, waiting %14, near '%15', battle '%16'",
            (_frames / _elapsed) toFixed 1,
            round (_slowest * 1000),
            count _units,
            { local _x } count _units,
            { !simulationEnabled _x } count _units,
            count units blufor,
            count units independent,
            count units civilian,
            count units opfor,
            count allGroups,
            count vehicles,
            count allDeadMen,
            diag_activeScripts,
            count (missionNamespace getVariable ["cba_common_waitUntilAndExecArray", []]),
            _town,
            _battle
        ];

        // Don't count the time that writing this line took
        _now = diag_tickTime;
        _args set [0, _now];
        _args set [1, _now];
        _args set [2, 0];
        _args set [3, 0];
    },
    0,
    [diag_tickTime, diag_tickTime, 0, 0]
] call CBA_fnc_addPerFrameHandler;
