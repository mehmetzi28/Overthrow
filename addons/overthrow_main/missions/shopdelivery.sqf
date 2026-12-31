private _civ = OT_interactingWith;

private _cat = _civ getVariable "OT_shopCategory";

private _startpos = getPos player;
private _starttown = _startpos call OT_fnc_nearestTown;
private _itemcls = "";

private _numitems = floor (1 + random 2);

//Find an item this store sells

if (_cat isEqualTo "Clothing") then {
    _itemcls = selectRandom OT_clothes_locals;
    _numitems = 1;
} else {
    {
        if ((_x select 0) isEqualTo _cat) exitWith {
            private _possible = (_x select 1) select { _x isNotEqualTo "" && { !(_x isKindOf "Bag_Base") } };
            if (_possible isNotEqualTo []) then { _itemcls = selectRandom _possible };
        };
    } forEach (OT_items);
};
if (_itemcls isEqualTo "") exitWith { [] };

private _worth = [OT_nation, _itemcls, 100] call OT_fnc_getPrice;
if (_worth > 20) then {
    _numitems = 1;
};

private _itemname = _itemcls call OT_fnc_weaponGetName;

//Find a destination
private _delivery = [_startpos, _starttown] call OT_fnc_getDeliveryDestination;
if (_delivery isEqualTo []) exitWith { [] }; //No other town can be reached from here
_delivery params ["_destinationName", "_destination"];

private _reward = floor ((_startpos distance2D _destination) * 0.005 * _numitems);

private _markerPos = _destination;
private _params = [_destination, _itemcls, _numitems, _reward, _starttown];

//Build a mission description and title
private _description = format ["The %1 store in %2 has a customer in %3 who can't come and pick up their order.", _cat, _starttown, _destinationName];
private _title = format ["Deliver %1 x %2 for %3 store in %4", _numitems, _itemname, _cat, _starttown];
private _steps = [
    format ["You get %1 x %2 when you accept. You need room for it in your inventory", _numitems, _itemname],
    "Take it to the customer at the marker and talk to them"
];
private _rewardText = format ["$%1, +2 support in %2", _reward, _starttown];
private _fails = format ["the customer dies. Failing costs 10 support in %1", _starttown];

//The data below is what is returned to the gun dealer/faction rep, _markerPos is where to put the mission marker, the code in {} brackets is the actual mission code, only run if the player accepts
[
    [_title, _description, _steps, _rewardText, _fails],
    _markerPos,
    {
        params ["_destination", "_itemcls", "_numitems"];
        if !(player canAdd [_itemcls, _numitems]) exitWith {
            "You don't have enough room in your inventory for the items" call OT_fnc_notifyMinor;
            false;
        };
        private _group = createGroup civilian;
        _group setBehaviour "CARELESS";
        private _civ = _group createUnit [OT_civType_local, _destination, [], 0, "NONE"];
        _civ disableAI "MOVE";
        _civ setVariable ["OT_delivery", [_itemcls, _numitems], true];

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
            player addItem _itemcls;
            _count = _count + 1;
        };
        format ["%1 x %2 added to inventory", _numitems, _itemcls call OT_fnc_weaponGetName] call OT_fnc_notifyMinor;
        true;
    },
    {
        //Fail check... is customer ded?
        params ["", "", "", "", "", "_civ"];
        !alive _civ;
    },
    {
        //Success Check.. items were delivered
        params ["", "", "", "", "", "_civ"];
        _civ getVariable ["OT_deliveryDone", false];
    },
    {
        params ["", "_itemcls", "_numitems", "_reward", "_starttown", "_civ", "_wassuccess"];
        _civ call OT_fnc_cleanup;

        //If mission was a success
        if (_wassuccess) then {
            private _player = _civ getVariable ["OT_deliveredBy", objNull];

            //apply support and pay money
            [
                _reward,
                format [
                    "Delivered %1 x %2",
                    _numitems,
                    _itemcls call OT_fnc_weaponGetName
                ]
            ] remoteExec ["OT_fnc_money", _player, false];
            [_starttown, 2] call OT_fnc_support;
        } else {
            [_starttown, -10, format ["Failed Delivery of %1 x %2", _numitems, _itemcls call OT_fnc_weaponGetName]] call OT_fnc_support;
        };
    },
    _params
];
