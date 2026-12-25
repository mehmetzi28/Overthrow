/*
    Description:
    Creates the dialog to change money, and sets the money.
    Parameters:
        _unit: OBJECT - Unit to change the money of
    Usage:
    [_hoveredEntity] call OT_zenSetMoney;
    Returns: BOOL - Dialog created
*/

params ["_unit"];

if (isNull _unit || { !isPlayer _unit }) exitWith {
    "Place this module on a player" call OT_fnc_notifyMinor;
    false;
};

[
    "Set Unit Money",
    [
        [
            "EDIT",
            "Set this units money to",
            "0"
        ]
    ],
    {
        params ["_result", "_unit"];
        _unit setVariable ["money", parseNumber (_result # 0), true];
    },
    {},
    _unit
] call zen_dialog_fnc_create;
