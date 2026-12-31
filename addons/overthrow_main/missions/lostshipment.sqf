//A crate has fallen off a truck, find it and bring it back to the shop
params ["_id", "_jobparams"];
_jobparams params ["_town"];

private _shopPos = getPosATL player;
private _spot = [_shopPos, 600, 1600] call OT_fnc_jobFindSpot;
if (_spot isEqualTo []) exitWith { [] };

//The crate is somewhere in the circle, but not in the middle
private _radius = 150;
private _area = _spot getPos [random 120, random 360];
_area set [2, 0];

private _money = 200 + 10 * round ((_shopPos distance2D _spot) * 0.015);
private _guards = selectRandom [0, 0, 2, 3];
private _params = [_id, _spot, _area, _radius, _shopPos, _town, _money, _guards];

//Build a mission description and title
private _description = "A crate for this shop never arrived. The driver says that it fell off the truck somewhere out there, and only remembers roughly where.";
private _title = format ["Find the lost shipment near %1", _spot call OT_fnc_nearestTown];
private _steps = [
    "Search the circle on the map. You are told when somebody is within 50 m of the crate",
    "Hold the action key at the crate to take the shipment",
    "Bring it back to this shop"
];
if (_guards > 0) then {
    _steps set [1, "Hold the action key at the crate to take the shipment. Bandits have been seen there"];
};
private _reward = format ["$%1, +3 support in %2", _money, _town];

[
    [_title, _description, _steps, _reward, "whoever carries the shipment dies"],
    _area,
    {
        params ["_id", "_spot", "_area", "_radius", "", "", "", "_guards"];

        private _crate = createVehicle ["Land_CratesWooden_F", _spot, [], 0, "CAN_COLLIDE"];
        if (isNull _crate) exitWith { false };
        _crate setDir random 360;
        _crate setVectorUp (surfaceNormal _spot);
        _crate allowDamage false;
        [_crate, "Take the shipment", 6] remoteExec ["OT_fnc_jobAddAction", 0, _crate];

        private _group = grpNull;
        if (_guards > 0) then { _group = [_spot, _guards] call OT_fnc_jobSpawnBandits };

        [_id, "Search the circle on the map", _area, _radius] call OT_fnc_jobUpdate;
        _this append [_crate, _group];
        true;
    },
    {
        //Fail check... did the carrier die, or leave the game?
        params ["", "", "", "", "", "", "", "", "_crate"];
        isNull _crate || { _crate getVariable ["OT_jobDone", false] && { !alive (_crate getVariable ["OT_jobDoneBy", objNull]) } };
    },
    {
        params ["_id", "_spot", "_area", "_radius", "_shopPos", "", "", "", "_crate"];

        if !(_crate getVariable ["OT_jobDone", false]) exitWith {
            if !(isNull ([_spot, 50] call OT_fnc_jobNearestPlayer)) then {
                [_id, "The crate is very close, look around", _area, _radius] call OT_fnc_jobUpdate;
            };
            false;
        };

        private _carrier = _crate getVariable ["OT_jobDoneBy", objNull];
        if !(isObjectHidden _crate) then {
            [_crate, true] remoteExec ["hideObjectGlobal", 2, false];
        };
        [_id, format ["%1 has the shipment, bring it back to the shop", name _carrier], _shopPos] call OT_fnc_jobUpdate;
        alive _carrier && { (_carrier distance2D _shopPos) < 10 };
    },
    {
        params ["", "", "", "", "", "_town", "_money", "", ["_crate", objNull], ["_group", grpNull], ["_wassuccess", false]];

        if (_wassuccess) then {
            [_money, "Lost shipment returned"] remoteExec ["OT_fnc_money", _crate getVariable ["OT_jobDoneBy", objNull], false];
            [_town, 3, "Lost shipment returned"] call OT_fnc_support;
        };
        deleteVehicle _crate;
        if !(isNull _group) then { [_group] call OT_fnc_cleanup };
    },
    _params
];
