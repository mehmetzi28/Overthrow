params ["_jobid", "_jobparams"];
_jobparams params ["_faction"];

private _factionPos = server getVariable [format ["factionrep%1", _faction], []];
private _destinationName = _factionPos call OT_fnc_nearestTown;
private _params = [_destinationName, _faction];
private _markerPos = server getVariable [_destinationName, []];
private _factionName = server getVariable format ["factionname%1", _faction];

//Build a mission description and title
private _description = format ["%1 would prefer if %2 was controlled by the resistance.", _factionName, _destinationName];
private _title = format ["Capture %1 for %2", _destinationName, _factionName];
private _steps = [
    format ["Lower the stability of %1 to zero. Killing Gendarmerie there, graffiti and other jobs all help", _destinationName],
    "Win the battle for the town once NATO sends its troops"
];
private _reward = format ["$2,500 resistance funds, +10 standing with %1, +10 stability in the town", _factionName];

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
        params ["_destinationName"];

        _destinationName in (server getVariable ["NATOabandoned", []]);
    },
    {
        params ["_destinationName", "_faction", "_wassuccess"];

        //If mission was a success
        if (_wassuccess) then {
            [
                {
                    params ["_faction", "_destinationName"];

                    [_destinationName, 10] call OT_fnc_stability;
                    [2500] call OT_fnc_resistanceFunds;
                    server setVariable [format ["standing%1", _faction], (server getVariable [format ["standing%1", _faction], 0]) + 10, true];

                    private _factionName = server getVariable format ["factionname%1", _faction];
                    format ["Incoming message from %1: %2 captured. Donating $2500 to the resistance and will help with efforts to ease the local populace. (+10 stability, +10 %1)", _factionName, _destinationName] remoteExec ["OT_fnc_notifyMinor", 0, false];
                },
                [_faction, _destinationName],
                2
            ] call CBA_fnc_waitAndExecute;
        };
    },
    _params
];
