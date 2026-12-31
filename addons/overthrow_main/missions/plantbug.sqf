//Sneak up to a NATO base and plant a listening device
params ["_id", "_jobparams"];
_jobparams params ["_faction"];

private _factionName = server getVariable format ["factionname%1", _faction];
private _from = getPosATL player;
private _abandoned = server getVariable ["NATOabandoned", []];

//One of the closest bases and radio towers that NATO still holds
private _targets = ((server getVariable ["NATOobjectives", []]) + (server getVariable ["NATOcomms", []])) select {
    _x params ["_pos", "_name"];
    !(_name in _abandoned) && { (_pos distance2D _from) > 500 } && { [_from, _pos] call OT_fnc_regionIsConnected };
};
if (_targets isEqualTo []) exitWith { [] };
_targets = [_targets, [], { (_x select 0) distance2D _from }, "ASCEND"] call BIS_fnc_sortBy;
(selectRandom (_targets select [0, 4])) params ["_basePos", "_base"];

private _spot = [_basePos, 60, 180, 4, true] call OT_fnc_jobFindSpot;
if (_spot isEqualTo []) exitWith { [] };

private _params = [_id, _spot, _base, _faction];

//Build a mission description and title
private _description = format ["%1 wants to know what NATO is talking about at %2. A generator at the edge of the base powers its radios.", _factionName, _base];
private _title = format ["Plant a listening device at %1", _base];
private _steps = [
    "Sneak up to the generator at the marker. It is guarded and may be in a restricted area, the night helps",
    "Hold the action key at the generator for 12 seconds. If NATO sees you doing it, you are wanted",
    "Get at least 300 m away from it"
];
private _reward = format ["$750, +5 standing with %1", _factionName];

[
    [_title, _description, _steps, _reward, "whoever planted the device dies before getting away, or the resistance takes the base first"],
    _spot,
    {
        params ["_id", "_spot"];

        private _generator = createVehicle ["Land_PowerGenerator_F", _spot, [], 0, "CAN_COLLIDE"];
        if (isNull _generator) exitWith { false };
        _generator setDir random 360;
        _generator allowDamage false;
        [_generator, "Plant the listening device", 12, true] remoteExec ["OT_fnc_jobAddAction", 0, _generator];

        [_id, "Get to the generator and plant the device", _spot] call OT_fnc_jobUpdate;
        _this pushBack _generator;
        true;
    },
    {
        params ["", "", "_base", "", "_generator"];
        if (isNull _generator) exitWith { true };
        if (_generator getVariable ["OT_jobDone", false]) exitWith {
            !alive (_generator getVariable ["OT_jobDoneBy", objNull]);
        };
        _base in (server getVariable ["NATOabandoned", []]);
    },
    {
        params ["_id", "_spot", "", "", "_generator"];
        if !(_generator getVariable ["OT_jobDone", false]) exitWith { false };

        private _player = _generator getVariable ["OT_jobDoneBy", objNull];
        [_id, format ["The device is planted. %1 has to get 300 m away", name _player]] call OT_fnc_jobUpdate;
        alive _player && { (_player distance2D _spot) > 300 };
    },
    {
        params ["", "", "_base", "_faction", ["_generator", objNull], ["_wassuccess", false]];

        if (_wassuccess) then {
            [750, format ["Listening device planted at %1", _base]] remoteExec ["OT_fnc_money", _generator getVariable ["OT_jobDoneBy", objNull], false];
            private _factionName = server getVariable format ["factionname%1", _faction];
            server setVariable [format ["standing%1", _faction], (server getVariable [format ["standing%1", _faction], 0]) + 5, true];
            format ["Incoming message from %1: We can hear them loud and clear. (+5 %1)", _factionName] remoteExec ["OT_fnc_notifyMinor", 0, false];
        };
        if !(isNull _generator) then { [_generator] call OT_fnc_cleanup };
    },
    _params
];
