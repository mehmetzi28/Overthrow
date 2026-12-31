params ["_id", "_jobparams"];
_jobparams params ["_base", "_markerPos"];

private _count = 0;
private _params = [_base, _count, _id];
//Build a mission description and title
private _description = format ["We need to know which forces NATO has at %1.", _base];
private _title = format ["Recon of %1", _base];
private _steps = [
    "Watch the base from a safe distance with binoculars or a rangefinder. NATO bases are restricted areas, so don't get too close",
    "Look at the leader of every group until you have found all of them. You may have to watch from more than one side"
];
private _reward = "$500 for the player closest to the base, and a list of the garrison for everyone";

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
        params ["_base", "_oldcount", "_id"];

        private _loc = server getVariable _base;
        private _players = [];
        {
            if (isPlayer _x && alive _x) then {
                _players pushBack _x;
            };
        } forEach (_loc nearEntities ["Man", OT_spawnDistance]);
        _players = _players apply { [_x distance _loc, _x] };
        _players sort true;

        if (_players isEqualTo []) exitWith { false };

        private _spawnid = spawner getVariable [format ["spawnid%1", _base], ""];
        if (_spawnid isEqualTo "") exitWith { false }; //Base has not been spawned yet
        //Get groups in spawn
        private _groups = spawner getVariable [_spawnid, []];
        if (_groups isEqualTo []) exitWith { false }; //Base is empty/not spawned atm

        private _count = 0;
        private _missed = 0;
        {
            private _group = _x;
            if ((typeName _group isEqualTo "GROUP") && !isNull (leader _group)) then {
                if (isNull objectParent leader _group) then {
                    if ((independent knowsAbout (leader _x)) <= 1.2) then { _missed = _missed + 1 } else { _count = _count + (count units _group) }; //does the resistance know about the leader of this group?
                }; //Removed check for vehicles as static guns are sometimes unspottable
            };
        } forEach (_groups);

        if (_oldcount < _count) then {
            format ["%2 units spotted at %1", _base, _count] remoteExec ["systemChat", (_players select 0) select 1, false];
        };

        _this set [1, _count];
        [_id, format ["%1 soldiers spotted, %2 groups left to find", _count, _missed]] call OT_fnc_jobUpdate;
        _missed isEqualTo 0;
    },
    {
        params ["_base", "", "", "_wassuccess"];

        //If mission was a success
        if (_wassuccess) then {
            private _loc = server getVariable _base;
            private _players = [];
            {
                if (isPlayer _x && alive _x) then {
                    _players pushBack _x;
                };
            } forEach (_loc nearEntities ["Man", OT_spawnDistance]);
            _players = _players apply { [_x distance _loc, _x] };
            _players sort true;

            if (_players isNotEqualTo []) then {
                [500] remoteExec ["OT_fnc_money", (_players select 0) select 1, false];
            };

            //Broadcast full recon report
            private _report = format ["Recon report (%1)<br/>", _base];
            _report = _report + format ["%1 x Soldiers<br/>", server getVariable [format ["garrison%1", _base], 0]];
            private _allVehs = (server getVariable [format ["vehgarrison%1", _base], []]) + (server getVariable [format ["airgarrison%1", _base], []]);
            {
                _x params ["_cls", "_num"];
                _report = _report + format ["%1 x %2<br/>", _num, _cls call OT_fnc_vehicleGetName];
            } forEach (_allVehs call BIS_fnc_consolidateArray);
            _report remoteExec ["OT_fnc_notifyMinor", 0, false];
        };
    },
    _params
];
