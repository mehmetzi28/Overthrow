params ["_jobid", "_jobparams"];
_jobparams params ["_town"];

private _markerPos = server getVariable [_town, []];

//Build a mission description and title
private _description = format ["It's time to tell NATO what we think of them and get the public behind the resistance in %1.", _town];
private _title = format ["Graffiti in %1", _town];
private _steps = [
    "Buy spray paint in a general store, they are marked with a ($) on the map",
    format ["Spray 5 tags on walls in %1 with the ACE self-interact key (Ctrl + Windows key by default)", _town],
    "Keep out of sight of NATO while you do it"
];
private _reward = format ["$200, +5 support. Every tag also lowers the stability of %1 by 2", _town];
private _startValue = server getVariable [format ["tagsin%1", _town], 0];
private _params = [_town, _startValue, _jobid];

//The data below is what is returned to the gun dealer/faction rep, _markerPos is where to put the mission marker, the code in {} brackets is the actual mission code, only run if the player accepts
[
    [_title, _description, _steps, _reward],
    _markerPos,
    {
        //No setup required for this mission
        true;
    },
    {
        //Fail check...
        false;
    },
    {
        //Success Check
        params ["_town", "_startValue", "_jobid"];
        private _done = (server getVariable [format ["tagsin%1", _town], 0]) - _startValue;
        [_jobid, format ["%1 of 5 tags done", _done min 5]] call OT_fnc_jobUpdate;

        _done >= 5;
    },
    {
        params ["_town", "", "", "_wassuccess"];

        //If mission was a success
        if (_wassuccess) then {
            private _player = spawner getVariable [format ["lasttagin%1", _town], player];
            [
                200
            ] remoteExec ["OT_fnc_money", _player, false];
            [_town, 5] call OT_fnc_support;
        };
    },
    _params
];
