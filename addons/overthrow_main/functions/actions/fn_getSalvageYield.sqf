/*
    Description:
    Returns the resources that can be salvaged from a wreck.

    Parameters:
        _cls: STRING - Class name of the vehicle

    Usage:
    (typeOf _wreck) call OT_fnc_getSalvageYield;

    Returns: ARRAY - [amount of steel, amount of plastic]
*/

params ["_cls"];

(cost getVariable [_cls, [100, 0, 0, 0]]) params ["", "", ["_costSteel", 0], ["_costPlastic", 0]];

private _steel = call {
    if (_costSteel > 80) exitWith { 8 };
    if (_costSteel > 40) exitWith { 6 };
    if (_costSteel > 20) exitWith { 5 };
    if (_costSteel > 10) exitWith { 4 };
    3;
};
private _plastic = [0, 1] select (_costPlastic > 0 && { (random 100) > 90 });

[_steel, _plastic];
