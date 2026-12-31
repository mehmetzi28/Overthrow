params ["", "_jobparams"];
_jobparams params ["_faction"];

private _reppos = server getVariable [format ["factionrep%1", _faction], getPos player];
private _roads = _reppos nearRoads 75;
private _destination = [];
if (_roads isNotEqualTo []) then {
    _destination = getPos (_roads select 0);
} else {
    _destination = _reppos;
};

private _itemcls = selectRandom (OT_allBLURifles + OT_allBLUGLRifles + OT_allBLUMachineGuns);
private _itemName = _itemcls call OT_fnc_weaponGetName;
private _numitems = floor (5 + random 15);

private _params = [_destination, _faction, _itemcls, _numitems];
private _markerPos = _destination;
private _factionName = server getVariable format ["factionname%1", _faction];

//Build a mission description and title
private _description = format ["%1 needs weapons and buys them from you.", _factionName];
private _title = format ["%1 requests %2 x %3", _factionName, _numitems, _itemName];
private _steps = [
    format ["Get at least %1 x %2, in one or more vehicles that you own", _numitems, _itemName],
    "Park within 30 m of the marker. The weapons are taken out and paid for, including extra ones of the same type"
];
private _reward = format ["The export value of the weapons, +5 standing with %1", _factionName];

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
        params ["_destination", "", "_itemcls", "_numitems"];
        private _numavailable = 0;
        {
            private _c = _x;
            if ((_x call OT_fnc_hasOwner) && (speed _x) < 0.1 && { !(_x isKindOf "CAManBase") }) then {
                {
                    _x params ["_cls", "_amt"];
                    _cls = _cls call BIS_fnc_baseWeapon;
                    if (_cls == _itemcls) then {
                        _numavailable = _numavailable + _amt;
                    };
                } forEach (_c call OT_fnc_unitStock);
            };
        } forEach (_destination nearObjects ["AllVehicles", 30]);

        _numavailable >= _numitems;
    },
    {
        params ["_destination", "_faction", "_itemcls", "_numitems", "_wassuccess"];

        //If mission was a success
        if (_wassuccess) then {
            //Take the weapons and count them
            private _numavailable = 0;
            private _driver = objNull;
            {
                private _c = _x;
                if ((_x call OT_fnc_hasOwner) && (speed _x) < 0.1 && { !(_x isKindOf "CAManBase") }) then {
                    {
                        _x params ["_cls", "_amt"];
                        private _basecls = _cls call BIS_fnc_baseWeapon;
                        if (_basecls == _itemcls) then {
                            _driver = driver _c;
                            [_c, _cls, _amt] call CBA_fnc_removeWeaponCargo;
                            _numavailable = _numavailable + _amt;
                        };
                    } forEach (_c call OT_fnc_unitStock);
                };
            } forEach (_destination nearObjects ["AllVehicles", 30]);

            // Pay whoever is there if the driver got out
            if (isNull _driver || { !isPlayer _driver }) then { _driver = [_destination, 100] call OT_fnc_jobNearestPlayer };

            //apply standing and pay money
            private _topay = ([OT_nation, _itemcls, 0] call OT_fnc_getSellPrice) * _numavailable;
            [
                _topay,
                format [
                    "Delivered %1 x %2 (+5 %3)",
                    _numitems,
                    _itemcls call OT_fnc_weaponGetName,
                    server getVariable format ["factionname%1", _faction]
                ]
            ] remoteExec ["OT_fnc_money", _driver, false];
            server setVariable [format ["standing%1", _faction], (server getVariable [format ["standing%1", _faction], 0]) + 5, true];
        };
    },
    _params
];
