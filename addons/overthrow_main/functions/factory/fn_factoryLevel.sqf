/*
    Description:
    The level of the factory, from 1 to 3. A factory from a campaign that was started before there
    were levels could already produce everything, so it counts as level 3.

    Usage: [] call OT_fnc_factoryLevel;

    Returns: NUMBER
*/

server getVariable ["factoryLevel", 3];
