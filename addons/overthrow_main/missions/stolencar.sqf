//Bandits have stolen a car, bring it back. Offered by gun dealers (with a town) and gangs (with a gang ID)
params ["_id", "_jobparams"];
_jobparams params ["_for"];

private _isGang = _for isEqualType 0;
private _name = _for;
if (_isGang) then {
    _name = (OT_civilians getVariable [format ["gang%1", _for], []]) param [8, "the gang"];
};

private _home = getPosATL player;
private _homeTown = _home call OT_fnc_nearestTown;

//One of the closest towns that can be reached by road
private _towns = (OT_allTowns - [_homeTown]) select {
    private _pos = server getVariable _x;
    (_pos distance2D _home) > 800 && { [_home, _pos] call OT_fnc_regionIsConnected };
};
if (_towns isEqualTo []) exitWith { [] };
_towns = [_towns, [], { (server getVariable _x) distance2D _home }, "ASCEND"] call BIS_fnc_sortBy;
private _town = selectRandom (_towns select [0, 5]);
private _spot = [server getVariable _town, 200, 700, 8] call OT_fnc_jobFindSpot;
if (_spot isEqualTo []) exitWith { [] };

private _cars = OT_vehTypes_civ select { _x isKindOf "Car" };
if (_cars isEqualTo []) exitWith { [] };
private _class = selectRandom _cars;
private _carName = _class call OT_fnc_vehicleGetName;

private _money = 300 + 10 * round ((_home distance2D _spot) * 0.01);
private _params = [_id, _spot, _home, _class, _for, _money];

//Build a mission description and title
private _description = format ["Bandits have stolen a %1 from a friend of ours and hide it near %2.", _carName, _town];
if (_isGang) then {
    _description = format ["Some amateurs were stupid enough to steal a %1 from %2. They hide it near %3.", _carName, _name, _town];
};
private _title = format ["Bring back the %1 from %2", _carName, _town];
private _steps = [
    "Go to the car at the marker. A few armed bandits guard it, fight them or sneak past",
    "Drive the car back here, the marker moves once somebody is in it",
    "Park it within 40 m of the marker and get out"
];
private _reward = format ["Up to $%1, less if the car is damaged. %2", _money, format [["+3 support in %1", "+5 reputation with %1"] select _isGang, _name]];
private _fails = ["the car is destroyed", "the car is destroyed. Failing costs 5 reputation"] select _isGang;

[
    [_title, _description, _steps, _reward, _fails],
    _spot,
    {
        params ["_id", "_spot", "", "_class"];

        private _car = createVehicle [_class, _spot, [], 0, "NONE"];
        if (isNull _car) exitWith { false };
        _car setDir random 360;
        _car setVectorUp (surfaceNormal _spot);
        _car setFuel (0.5 + random 0.4);

        private _group = [_spot, 2 + (server getVariable ["OT_difficulty", 1]) + floor random 2] call OT_fnc_jobSpawnBandits;
        [_id, "Get to the car", _spot] call OT_fnc_jobUpdate;
        _this append [_car, _group];
        true;
    },
    {
        //Fail check... is the car destroyed?
        params ["", "", "", "", "", "", "_car"];
        !alive _car;
    },
    {
        params ["_id", "_spot", "_home", "", "", "", "_car"];

        private _players = (crew _car) select { isPlayer _x && { alive _x } };
        if (_players isNotEqualTo []) then {
            _car setVariable ["OT_jobDoneBy", _players select 0];
            //The bandits don't care about players who hide their weapons, until they take the car
            if ((_car distance2D _spot) < 100 && { _car call OT_fnc_unitSeenCRIM }) then {
                {
                    [_x, false] remoteExec ["setCaptive", _x, false];
                } forEach _players;
            };
        };

        if (isNull (_car getVariable ["OT_jobDoneBy", objNull]) && { (_car distance2D _spot) < 50 }) exitWith { false };
        [_id, "Bring the car back and get out", _home] call OT_fnc_jobUpdate;
        alive _car && { (_car distance2D _home) < 40 } && { abs (speed _car) < 1 } && { (crew _car) isEqualTo [] };
    },
    {
        params ["", "", "_home", "", "_for", "_money", ["_car", objNull], ["_group", grpNull], ["_wassuccess", false]];

        private _isGang = _for isEqualType 0;
        if (_wassuccess) then {
            private _player = _car getVariable ["OT_jobDoneBy", objNull];
            if (isNull _player) then { _player = [_home, 200] call OT_fnc_jobNearestPlayer };
            if !(isNull _player) then {
                [round (_money * (1 - damage _car)), "Stolen car returned"] remoteExec ["OT_fnc_money", _player, false];
                if (_isGang) then { [_player, _for, 5, "Stolen car returned"] remoteExec ["OT_fnc_gangRep", _player, false] };
            };
            if !(_isGang) then { [_for, 3, "Stolen car returned"] call OT_fnc_support };
            deleteVehicle _car;
        } else {
            //This runs where the job was accepted, so the penalty goes to the player who took it
            if (_isGang) then { [player, _for, -5, "The stolen car wasn't returned"] call OT_fnc_gangRep };
            if (alive _car) then { [_car] call OT_fnc_cleanup };
        };
        if !(isNull _group) then { [_group] call OT_fnc_cleanup };
    },
    _params
];
