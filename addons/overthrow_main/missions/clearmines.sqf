//Old mines in a field near the town, disarm them or blow them up
params ["_id", "_jobparams"];
_jobparams params ["_town"];

private _spot = [server getVariable _town, 300, 900, 12] call OT_fnc_jobFindSpot;
if (_spot isEqualTo []) exitWith { [] };

private _params = [_id, _spot, _town];

//Build a mission description and title
private _description = format ["A farmer has found old mines in a field near %1. Nobody dares to go there anymore.", _town];
private _title = format ["Clear the mines near %1", _town];
private _steps = [
    "Go to the marker on foot. The field is marked with warning signs, and vehicles set off the mines",
    "Move slowly, the 5 mines lie within 15 m of the marker. Two of them also go off under your feet",
    "Look at a mine and disarm it with the ACE interact key (Windows key by default). You get a defusal kit if you have none. Blowing the mines up works too"
];
private _reward = format ["$800, +5 support in %1", _town];

[
    [_title, _description, _steps, _reward],
    _spot,
    {
        params ["_id", "_spot"];

        private _mines = [];
        {
            //Spread around the middle, so they don't lie on top of each other
            private _pos = _spot getPos [4 + random 10, _forEachIndex * 72 + random 40];
            _pos set [2, 0];
            private _mine = createMine [_x, _pos, [], 0];
            if !(isNull _mine) then {
                _mines pushBack _mine;
                independent revealMine _mine;
            };
        } forEach ["ATMine", "APERSMine", "ATMine", "APERSMine", "ATMine"];

        //Nothing to clear would count as a success
        if (count _mines < 5) exitWith {
            { deleteVehicle _x } forEach _mines;
            false;
        };

        private _signs = [];
        {
            private _pos = _spot getPos [22, _x];
            private _sign = createVehicle ["Land_Sign_Mines_F", _pos, [], 0, "CAN_COLLIDE"];
            _sign setDir _x;
            _signs pushBack _sign;
        } forEach [0, 90, 180, 270];

        if !("ACE_DefusalKit" in (items player)) then {
            if (player canAdd "ACE_DefusalKit") then {
                player addItem "ACE_DefusalKit";
                "Defusal kit added to inventory" call OT_fnc_notifyMinor;
            } else {
                "No room for a defusal kit in your inventory, you need to get one yourself" call OT_fnc_notifyMinor;
            };
        };
        _this append [_mines, _signs];
        true;
    },
    {
        //No fail
        false;
    },
    {
        params ["_id", "", "", "_mines"];
        private _left = { !isNull _x && { mineActive _x } } count _mines;
        [_id, format ["%1 of %2 mines cleared", count _mines - _left, count _mines]] call OT_fnc_jobUpdate;
        _left isEqualTo 0;
    },
    {
        params ["", "_spot", "_town", ["_mines", []], ["_signs", []], ["_wassuccess", false]];

        if (_wassuccess) then {
            private _player = [_spot, 200] call OT_fnc_jobNearestPlayer;
            if (isNull _player) then { _player = player };
            [800, "Mines cleared"] remoteExec ["OT_fnc_money", _player, false];
            [_town, 5, "Mines cleared"] call OT_fnc_support;
        };
        {
            if !(isNull _x) then { deleteVehicle _x };
        } forEach (_mines + _signs);
    },
    _params
];
