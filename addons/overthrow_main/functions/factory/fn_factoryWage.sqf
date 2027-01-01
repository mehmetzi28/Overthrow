/*
    Description:
    What one factory worker earns per hour. They are paid twice as much as workers of a business.

    Usage: [] call OT_fnc_factoryWage;

    Returns: NUMBER
*/

([OT_nation, "WAGE", 0] call OT_fnc_getPrice) * 2;
