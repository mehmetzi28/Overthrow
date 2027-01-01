/*
    Description:
    Pays the factory workers for an hour. If the resistance can't, they stop working until it can.
    Called by the resistance loop on the server.

    Usage: [] call OT_fnc_factoryWages;

    Returns: Nothing
*/

private _wage = [] call OT_fnc_factoryWage;
server setVariable ["factoryWage", _wage, true];
private _wages = (server getVariable ["Factoryemploy", 2]) * _wage;
private _paid = ([] call OT_fnc_resistanceFunds) >= _wages;
if (_paid && _wages > 0) then {
    [-_wages] call OT_fnc_resistanceFunds;
};
if (_paid isNotEqualTo (server getVariable ["factoryPaid", true])) then {
    server setVariable ["factoryPaid", _paid, true];
};
