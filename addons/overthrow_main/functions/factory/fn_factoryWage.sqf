/*
    Description:
    What one factory worker earns per hour. They are paid twice as much as workers of a business.

    Usage: [] call OT_fnc_factoryWage;

    Returns: NUMBER
*/

// Prices depend on the trade skill of the player, so clients show what the server charged last
private _charged = server getVariable ["factoryWage", -1];
if (!isServer && { _charged >= 0 }) exitWith { _charged };

([OT_nation, "WAGE", 0] call OT_fnc_getPrice) * 2;
