params ["", "_jobparams"];
_jobparams params ["_base", "_id"];

private _params = [_base, _id];

//Build a mission description and title
private _description = format ["We have received intel that a NATO officer is currently stationed at %1.", _base];
private _title = format ["NATO Officer at %1", _base];
private _steps = [format ["Find and kill the officer in %1. NATO defends the base, so come prepared", _base]];
private _reward = "NATO loses resources, which makes its next attacks weaker";
private _markerPos = server getVariable _base;

//The data below is what is returned to the gun dealer/faction rep, _markerPos is where to put the mission marker, the code in {} brackets is the actual mission code, only run if the player accepts
[
    [_title, _description, _steps, _reward],
    _markerPos,
    {
        //No setup required
        true;
    },
    {
        //Fail check...
        //no fail
        false;
    },
    {
        //Success.. easy.. if target is dedded
        params ["", "_id"];
        private _found = false;
        {
            if ((_x select 0) isEqualTo _id) exitWith { _found = true };
        } forEach (OT_NATOhvts);

        !_found;
    },
    {
        //we dont need to do anything
    },
    _params
];
