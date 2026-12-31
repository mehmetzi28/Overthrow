params ["", "_jobparams"];
_jobparams params ["_gangid"];
private _gang = OT_civilians getVariable [format ["gang%1", _gangid], []];

private _startpos = getPos player;
private _gangname = _gang select 8;
private _gangtown = _gang select 2;

//Find a destination
private _delivery = [_startpos, _gangtown] call OT_fnc_getDeliveryDestination;
if (_delivery isEqualTo []) exitWith { [] }; //No other town can be reached from here
_delivery params ["_destinationName", "_destination"];

private _numitems = floor (2 + random 4);
private _reward = floor ((_startpos distance2D _destination) * 0.01 * _numitems);

private _markerPos = _destination;
private _params = [_destination, _gangid, _numitems, _reward];

//Build a mission description and title
private _description = format ["%1 has a customer in %2 who is waiting for %3 x Ganja.", _gangname, _destinationName, _numitems];
private _title = format ["Deliver %2 x Ganja for %1", _gangname, _numitems];
private _steps = [
    format ["You get the Ganja when you accept. You need room for %1 x Ganja in your inventory", _numitems],
    "Take it to the customer at the marker and talk to them",
    "Keep out of sight of NATO, they search people"
];
private _rewardText = format ["$%1, +5 reputation with %2", _reward, _gangname];
private _fails = "the customer dies. Failing costs 5 reputation";

//The data below is what is returned to the gun dealer/faction rep, _markerPos is where to put the mission marker, the code in {} brackets is the actual mission code, only run if the player accepts
[
    [_title, _description, _steps, _rewardText, _fails],
    _markerPos,
    {
        params ["_destination", "", "_numitems"];
        if !(player canAdd ["OT_Ganja", _numitems]) exitWith {
            "You don't have enough room in your inventory for the Ganja" call OT_fnc_notifyMinor;
            false;
        };
        private _group = createGroup civilian;
        _group setBehaviour "CARELESS";
        private _civ = _group createUnit [OT_civType_local, _destination, [], 0, "NONE"];
        _civ disableAI "MOVE";
        _civ setVariable ["OT_delivery", ["OT_Ganja", _numitems], true];

        private _identity = call OT_fnc_randomLocalIdentity;
        _identity pushBack (selectRandom OT_voices_local);
        [_civ, _identity] call OT_fnc_applyIdentity;

        //Make sure hes in the group
        [_civ] joinSilent nil;
        [_civ] joinSilent _group;
        _group setVariable ["Vcm_Disable", true, true];
        _this pushBack _civ;

        //give the items to the player
        private _count = 0;
        while { _count < _numitems } do {
            player addItem "OT_Ganja";
            _count = _count + 1;
        };
        format ["%1 x Ganja added to inventory", _numitems] call OT_fnc_notifyMinor;
        true;
    },
    {
        //Fail check... is customer ded?
        params ["", "", "", "", "_civ"];
        !alive _civ;
    },
    {
        //Success Check.. items were delivered
        params ["", "", "", "", "_civ"];
        _civ getVariable ["OT_deliveryDone", false];
    },
    {
        params ["", "_gangid", "_numitems", "_reward", "_civ", "_wassuccess"];
        _civ call OT_fnc_cleanup;

        //If mission was a success
        if (_wassuccess) then {
            private _player = _civ getVariable ["OT_deliveredBy", objNull];
            //apply standing and pay money
            [
                _reward,
                format [
                    "Delivered %1 x Ganja",
                    _numitems
                    //,_gang select 8
                ]
            ] remoteExec ["OT_fnc_money", _player, false];
            [_player, _gangid, 5] call OT_fnc_gangRep;
            //Give resources to the gang
            private _gang = OT_civilians getVariable [format ["gang%1", _gangid], []];
            //The gang may be gone by now
            if (_gang isNotEqualTo []) then {
                _gang set [6, (_gang select 6) + 100];
                OT_civilians setVariable [format ["gang%1", _gangid], _gang, true];
            };
        } else {
            //This runs where the job was accepted, so the penalty goes to the player who took it
            [player, _gangid, -5, format ["Failed delivery of %1 x Ganja", _numitems]] call OT_fnc_gangRep;
        };
    },
    _params
];
