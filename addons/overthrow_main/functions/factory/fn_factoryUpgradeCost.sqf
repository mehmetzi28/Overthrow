/*
    Description:
    What the next level of the factory costs.

    Usage: [] call OT_fnc_factoryUpgradeCost;

    Returns: ARRAY - [money, steel], or an empty array at the highest level
*/

switch ([] call OT_fnc_factoryLevel) do {
    case 1: { [200000, 100] };
    case 2: { [500000, 200] };
    default { [] };
};
