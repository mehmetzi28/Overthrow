/*
    Description:
    How fast the workers make the factory. The first two are enough for the normal speed, each one
    after that adds 10%.

    Usage: [] call OT_fnc_factorySpeed;

    Returns: NUMBER - 1 is the normal speed. Doesn't include the lobby setting
*/

private _workers = server getVariable ["Factoryemploy", 2];
if (_workers < 2) exitWith { (_workers max 0) * 0.5 };
1 + ((_workers - 2) * 0.1);
