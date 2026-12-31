//This code is called by the gun dealer or faction rep to retrieve the description and parameters of the mission
params ["_id"];
private _title = "Kill NATO";

private _groups = [allGroups, [], { (leader _x) distance2D player }, "ASCEND", { (side leader _x) isEqualTo blufor && (units _x) isNotEqualTo [] && ((leader _x) distance2D player) < 300 }] call BIS_fnc_sortBy;
if (_groups isEqualTo []) exitWith { [] };

private _group = _groups select 0;
private _numtokill = count units _group;

private _money = _numtokill * 25;

//Build a mission description
private _description = "Nothing spurs on the resistance more than just killing some blues.";
private _steps = [
    format ["Find the group of %1 NATO soldiers near the marker. They were seen there just now, but they can move on", _numtokill],
    "Take care of all of them"
];
private _reward = format ["$%1", _money];
private _params = [_group, _money, _numtokill, _id];

//The data below is what is returned to the gun dealer/faction rep, _markerPos is where to put the mission marker, the code in {} brackets is the actual mission code, only run if the player accepts
[
    [_title, _description, _steps, _reward],
    getPos leader _group,
    {
        //No setup
        true;
    },
    {
        //No fail
        false;
    },
    {
        //Success Check
        params ["_group", "", "_numtokill", "_id"];
        private _numleft = { alive _x } count (units _group);
        [_id, format ["%1 of %2 soldiers killed", _numtokill - _numleft, _numtokill]] call OT_fnc_jobUpdate;
        _numleft isEqualTo 0;
    },
    {
        params ["", "_money", "", "", "_wassuccess"];
        if (_wassuccess) then {
            [_money] call OT_fnc_money;
        };
    },
    _params
];
