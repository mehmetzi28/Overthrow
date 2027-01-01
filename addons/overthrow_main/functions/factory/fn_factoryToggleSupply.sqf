/*
    Description:
    Turns the deliveries from businesses to the factory on or off, from the factory screen.

    Usage: [] call OT_fnc_factoryToggleSupply;

    Returns: Nothing
*/

server setVariable ["factorySupply", !(server getVariable ["factorySupply", true]), true];
[] call OT_fnc_factoryRefresh;
