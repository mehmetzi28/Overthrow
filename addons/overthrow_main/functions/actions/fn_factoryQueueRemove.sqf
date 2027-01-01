private _queue = server getVariable ["factoryQueue", []];
private _idx = lbCurSel 1501;
if (_idx < 0 || _idx >= count _queue) exitWith {};

_queue deleteAt _idx;
server setVariable ["factoryQueue", _queue, true];

[] call OT_fnc_factoryRefresh;
