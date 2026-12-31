params [
    "_pos",
    "_strength",
    "_success",
    "_fail",
    "_params",
    "_garrison",
    ["_isCounterAttack", false] // NATO started it, so it's limited in size
];
private _paid = _strength max 0;
private _numPlayers = count (allPlayers - (entities "HeadlessClient_F"));
private _popControl = call OT_fnc_getControlledPopulation;

if (_strength < 150) then { _strength = 150 };
if (_strength > 2500) then { _strength = 2500 };

if (_numPlayers > 2) then {
    _strength = round (_strength * 1.2);
};
if (_numPlayers > 4) then {
    _strength = round (_strength * 1.5);
};
private _diff = server getVariable ["OT_difficulty", 1];
if (_diff isEqualTo 0) then {
    _strength = round (_strength * 0.5);
};
if (_diff isEqualTo 2) then {
    _strength = round (_strength * 2);
};
if (_popControl > 3000) then {
    _strength = round (_strength * 1.5);
};
_strength = round (_strength * OT_battleSize);
private _available = _strength;

// How many squads of infantry are sent at most, every one of them costs frames
private _squadsLeft = 999;
if (_isCounterAttack) then {
    _squadsLeft = 2 max round (([4, 6, 8] select _diff) * OT_battleSize);
};

spawner setVariable ["NATOattackforce", [], false];
//determine possible vectors && distribute strength to each

private _abandoned = server getVariable ["NATOabandoned", []];

([_pos] call OT_fnc_NATOGetAttackVectors) params ["_ground", "_air"];

//Only drive where there is a good road, everybody else comes by air
if (_isCounterAttack && { _air isNotEqualTo [] }) then {
    _ground = [_pos, _ground] call OT_fnc_NATOfilterByRoad;
};

//Send ground forces by air
private _count = 0;

{
    _x params ["_obpos", "_name", "_pri"];

    private _dir = (_pos getDir _obpos);
    private _ao = [_pos, _dir] call OT_fnc_getAO;

    if (_pri > 100 && _popControl > 1000 && _popControl > (random 2000)) then {
        [_obpos, _ao, _pos, 0] spawn OT_fnc_NATOAPCInsertion;
        _squadsLeft = _squadsLeft - 1;
    } else {
        [_obpos, _ao, _pos, false, 0] spawn OT_fnc_NATOGroundForces;
        _squadsLeft = _squadsLeft - 2;
    };

    diag_log format ["Overthrow: NATO Sent ground forces from %1 %2", _name, str _obpos];
    _strength = _strength - 200;
    if (_strength >= 150 && _squadsLeft >= 2) then {
        _ao = [_pos, _dir] call OT_fnc_getAO;
        [_obpos, _ao, _pos, false, 120] spawn OT_fnc_NATOGroundForces;
        _strength = _strength - 200;
        _squadsLeft = _squadsLeft - 2;
        diag_log format ["Overthrow: NATO Sent extra ground forces from %1 %2", _name, str _obpos];
    };
    if (_strength <= 0 || _squadsLeft < 2) exitWith {};
} forEach (_ground);

sleep 2;

//Send ground forces by land
//Without a base in reach by land, somebody always comes by air
if (_squadsLeft > 0 && { _strength >= 150 || _ground isEqualTo [] }) then {
    {
        _x params ["_obpos", "_name", "_pri"];

        private _dir = (_pos getDir _obpos);
        private _ao = [_pos, _dir] call OT_fnc_getAO;
        [_obpos, _ao, _pos, true, 300] spawn OT_fnc_NATOGroundForces;
        diag_log format ["Overthrow: NATO Sent ground forces by air from %1 %2", _name, str _obpos];
        _strength = _strength - 150;
        _squadsLeft = _squadsLeft - 1;

        if (_pri > 600 && _strength >= 500 && _squadsLeft > 0) then {
            _ao = [_pos, _dir] call OT_fnc_getAO;
            [_obpos, _ao, _pos, true, 420] spawn OT_fnc_NATOGroundForces;
            _strength = _strength - 150;
            _squadsLeft = _squadsLeft - 1;
            diag_log format ["Overthrow: NATO Sent extra ground forces by air from %1 %2", _name, str _obpos];
        };
        _count = _count + 1;

        if (_strength <= 0 || _count isEqualTo 4 || _squadsLeft <= 0) exitWith {};
    } forEach (_air);
};
sleep 2;

if (_strength > 500 && _air isNotEqualTo []) then {
    //Send CAS
    (_air select 0) params ["_obpos", "_name"];
    [_obpos, _pos, 10] spawn OT_fnc_NATOAirSupport;
    _strength = _strength - 300;
    diag_log format ["Overthrow: NATO Sent CAS from %1 %2", _name, str _obpos];
};
sleep 2;

if (_popControl > 1000 && _strength > 1000 && _air isNotEqualTo []) then {
    //Send more CAS
    private _from = selectRandom _air;
    _from params ["_obpos", "_name"];
    [_obpos, _pos, 120] spawn OT_fnc_NATOAirSupport;
    _strength = _strength - 300;
    diag_log format ["Overthrow: NATO Sent extra CAS from %1 %2", _name, str _obpos];
};
sleep 2;

if (_popControl > 2000 && _strength > 1500) then {
    //Send delayed fixed-wing CAS
    [nil, _pos, 400] spawn OT_fnc_NATOScrambleJet;
};

//Send ground support
if ((_ground isNotEqualTo []) && (_strength > 250)) then {
    (_ground select 0) params ["_obpos", "_name"];
    private _send = 100;
    if (_strength > 1000) then {
        _send = 300;
    };
    if (_strength > 1500) then {
        _send = 500;
    };
    _strength = _strength - _send;
    [_obpos, _pos, _send, 0] spawn OT_fnc_NATOGroundSupport;
    diag_log format ["Overthrow: NATO Sent ground support from %1 %2", _name, str _obpos];
};
sleep 2;

//Send tanks
if ((_ground isNotEqualTo []) && (_strength > 1500) && (_popControl > 500)) then {
    (_ground select 0) params ["_obpos", "_name"];
    [_obpos, _pos, 100, 0] spawn OT_fnc_NATOTankSupport;
    _strength = _strength - 500;
    diag_log format ["Overthrow: NATO Sent tank from %1 %2", _name, str _obpos];
};
sleep 2;

//Send delayed APC in mid-game
if (_popControl > 1000) then {
    {
        _x params ["_obpos", "_name"];
        if (_strength >= 200 && _squadsLeft > 0) then {
            private _dir = (_pos getDir _obpos);
            private _ao = [_pos, _dir] call OT_fnc_getAO;
            [_obpos, _ao, _pos, 300] spawn OT_fnc_NATOAPCInsertion;
            diag_log format ["Overthrow: NATO Sent APC reinforcements from %1", _name];
            _strength = _strength - 200;
            _squadsLeft = _squadsLeft - 1;
        };
    } forEach (_ground);
};
sleep 2;

private _isCoastal = false;
private _seaAO = [];

//Sea?

_pos call {
    private _p = _this getPos [500, 0];
    if (surfaceIsWater _p) exitWith {
        _isCoastal = true;
        _seaAO = _p;
    };
    _p = _this getPos [500, 90];
    if (surfaceIsWater _p) exitWith {
        _isCoastal = true;
        _seaAO = _p;
    };
    _p = _this getPos [500, 180];
    if (surfaceIsWater _p) exitWith {
        _isCoastal = true;
        _seaAO = _p;
    };
    _p = _this getPos [500, 270];
    if (surfaceIsWater _p) exitWith {
        _isCoastal = true;
        _seaAO = _p;
    };
};

private _unused = ((_strength / _available) max 0) min 1;
diag_log format ["Overthrow: Attack start on %1", _pos];
private _delay = 0;

if (_isCoastal && OT_NATO_Navy_HQ isNotEqualTo "" && !(OT_NATO_Navy_HQ in _abandoned) && (random 100) > 70) then {
    private _numgroups = 1;
    if (_strength > 100) then { _numgroups = 2 };
    if (_strength > 200) then { _numgroups = 3 };

    private _p = getMarkerPos OT_NATO_Navy_HQ;
    private _count = 0;
    while { _count < _numgroups } do {
        diag_log format ["Overthrow: NATO Sent navy support from %1", OT_NATO_Navy_HQ];
        [_p getPos [random 100, random 360], _seaAO, _delay] spawn OT_fnc_NATOSeaSupport;
        _count = _count + 1;
        _delay = _delay + 20;
    };
};
private _start = round (time);
server setVariable ["QRFpos", _pos, true];
["OT_QRFstart", []] call CBA_fnc_globalEvent;
server setVariable ["QRFprogress", 0, true];

// Zeus can start the fighting early or change the progress, see OT_fnc_zenBattleStatus
spawner setVariable ["QRFoverride", nil, false];
waitUntil {
    sleep 1;
    (time - _start) > 600 || { !isNil { spawner getVariable "QRFoverride" } };
};
if ((time - _start) <= 600) then {
    // Started early, so skip the countdown on everyone's screen as well
    { OT_QRFstart = time - 601 } remoteExec ["call", 0, false];
    spawner setVariable ["QRFstart", time - 601, true];
};

private _timeout = time + 800; // ~13 minutes
private _maxTime = time + 1800; // 30 minutes

private _over = false;
private _progress = 0;

while {
    sleep 5;
    !_over;
} do {
    private _alive = 0;
    private _enemy = 0;

    private _unitsAO = [_pos, 200, 200, 0, false] nearEntities [["CAManBase"], false, true, true] select { !(_x getVariable ["ace_isunconscious", false]) };
    _alive = blufor countSide _unitsAO;
    {
        if (side _x isEqualTo independent || captive _x) then {
            // Players count twice
            _enemy = _enemy + ([1, 2] select (isPlayer _x));
        };
    } forEach _unitsAO;

    if (_alive isEqualTo 0) then { _enemy = _enemy * 8 }; //If no NATO present, cap it faster

    if (time > _timeout && { _alive isEqualTo 0 && _enemy isEqualTo 0 }) then { _enemy = 1 };

    _progress = _progress + ((-20 max (_alive - _enemy)) min 10);

    private _override = spawner getVariable "QRFoverride";
    if (!isNil "_override") then {
        _progress = _override * 1500;
        spawner setVariable ["QRFoverride", nil, false];
    };

    private _progressPercent = 0;
    if (_progress isNotEqualTo 0) then { _progressPercent = _progress / 1500 };
    server setVariable ["QRFprogress", _progressPercent, true];

    if ((abs _progress) >= 1500 || time > _maxTime) then {
        //Someone has won
        _over = true;
    };
};

if (_progress > 0) then {
    //Nato has won
    _params call _success;

    //Half of what wasn't needed for the attack goes back into the reserves
    isNil {
        server setVariable ["NATOresources", round ((server getVariable ["NATOresources", 0]) + _paid * _unused * 0.5), true];
    };
    {
        if (side _x isEqualTo blufor) then {
            if ((units _x) isNotEqualTo []) then {
                private _lead = (units _x) select 0;
                private _g = (_lead getVariable ["garrison", ""]);
                if !(_g isEqualType "") then { _g = "HQ" };
                if (_g isEqualTo "HQ") then {
                    if (!isNull objectParent _lead) then {
                        [objectParent _lead] call OT_fnc_cleanup;
                    } else {
                        if ([_lead] call OT_fnc_inSpawnDistance) then {
                            {
                                _x setVariable ["garrison", _garrison, true];
                            } forEach (units _x);
                        } else {
                            [_x] call OT_fnc_cleanup;
                        };
                    };
                };
            } else {
                deleteGroup _x;
            };
        };
    } forEach (groups blufor);
    {
        if (side _x isEqualTo blufor) then {
            if (_x getVariable ["garrison", ""] isEqualTo "HQ") then {
                [_x] call OT_fnc_cleanup;
            };
        };
    } forEach (vehicles);
} else {
    _params call _fail;

    //NATO gets pushed back. Replacing the losses costs half of the attack again, but it never runs into deep debt
    isNil {
        private _resources = server getVariable ["NATOresources", 0];
        server setVariable ["NATOresources", round (_resources min ((_resources - _paid * (1 - _unused) * 0.5) max -500)), true];
        server setVariable ["NATOresourceGain", 0, true];
    };

    //The remaining attackers have nothing left to do, despawn them when nobody is near
    {
        private _group = _x;
        if (side _group isEqualTo blufor && { (units _group) findIf { (_x getVariable ["garrison", ""]) isEqualTo "HQ" && { isNil { _x getVariable "hvt_id" } } } > -1 }) then {
            [_group] call OT_fnc_cleanup;
        };
    } forEach (groups blufor);
    {
        if (side _x isEqualTo blufor && { (_x getVariable ["garrison", ""]) isEqualTo "HQ" }) then {
            [_x] call OT_fnc_cleanup;
        };
    } forEach (vehicles);
};
server setVariable ["NATOlastattack", time, true]; //Ensures NATO takes some time after a QRF to recover (even if they win)
server setVariable ["QRFpos", nil, true];
["OT_QRFend", []] call CBA_fnc_globalEvent;
server setVariable ["QRFprogress", nil, true];
server setVariable ["NATOattacking", "", true];

// The markers of a town are hidden during its battle and still show the old owner. Does nothing for bases
[_garrison, 0] call OT_fnc_stability;
