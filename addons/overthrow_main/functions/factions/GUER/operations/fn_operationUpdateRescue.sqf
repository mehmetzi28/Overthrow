/*
    Description:
    Watches the prisoners and lets them follow their rescuer. Runs every 2 seconds on the server.

    Parameters:
        _op: HASHMAP - Operation

    Returns: Nothing
*/

params ["_op"];

private _alive = (_op get "prisoners") select { alive _x };
if (count _alive < (_op get "living")) then {
    _op set ["living", count _alive];
    "One of the prisoners has died" remoteExec ["OT_fnc_notifyBad", 0, false];
};
if (_alive isEqualTo []) exitWith {
    _op set ["status", "fail"];
};
if !(_op getOrDefault ["freed", false]) exitWith {};

private _destination = _op get "destination";
if (_alive findIf { (_x distance2D _destination) > 40 || { abs speed vehicle _x > 5 } } isEqualTo -1) exitWith {
    {
        if !(isNull objectParent _x) then {
            unassignVehicle _x;
            moveOut _x;
        };
        _x setVariable ["OT_escort", objNull, true];
    } forEach _alive;
    _op set ["status", "success"];
};

private _escort = _op get "escort";
{
    [_x, _escort] call OT_fnc_operationFollow;
} forEach _alive;
