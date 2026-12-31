//This code is called by the gun dealer or faction rep to retrieve the description and parameters of the mission
params ["_id"];
private _title = "Kill NATO";

private _groups = [allGroups, [], { (leader _x) distance2D player }, "ASCEND", { (side leader _x) isEqualTo blufor && (units _x) isNotEqualTo [] && ((leader _x) distance2D player) < 300 }] call BIS_fnc_sortBy;
if (_groups isEqualTo []) exitWith { [] };

private _group = _groups select 0;
private _units = (units _group) select { alive _x };
private _numtokill = count _units;

private _money = _numtokill * 25;

//Build a mission description
private _description = "Nothing spurs on the resistance more than just killing some blues.";
private _steps = [
    format ["Find the group of %1 NATO soldiers near the marker. They were seen there just now, but they can move on", _numtokill],
    "Take care of all of them"
];
private _reward = format ["$%1", _money];
private _params = [_units, _money, _numtokill, _id, 0];

//The data below is what is returned to the gun dealer/faction rep, _markerPos is where to put the mission marker, the code in {} brackets is the actual mission code, only run if the player accepts
[
    [_title, _description, _steps, _reward],
    getPos leader _group,
    {
        //No setup
        true;
    },
    {
        //Fail check... they are gone, but not all of them were killed
        params ["_units", "", "_numtokill", "", "_killed"];
        if (_units isEqualTo [] && _killed < _numtokill) exitWith {
            "The NATO soldiers have left the area" remoteExec ["OT_fnc_notifyMinor", 0, false];
            true;
        };
        false;
    },
    {
        //Success Check
        params ["_units", "", "_numtokill", "_id", "_killed"];
        // Soldiers who despawn are null, only a body counts
        _killed = _killed + ({ !isNull _x && !alive _x } count _units);
        _this set [0, _units select { alive _x }];
        _this set [4, _killed];
        [_id, format ["%1 of %2 soldiers killed", _killed, _numtokill]] call OT_fnc_jobUpdate;
        _killed >= _numtokill;
    },
    {
        params ["", "_money", "", "", "", "_wassuccess"];
        if (_wassuccess) then {
            [_money] call OT_fnc_money;
        };
    },
    _params
];
