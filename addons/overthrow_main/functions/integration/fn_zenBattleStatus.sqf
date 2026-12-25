/*
    Description:
    Shows who is winning the current battle, and lets Zeus change that. Setting it all the way to either
    side ends the battle.

    Usage: [] call OT_fnc_zenBattleStatus;
    Returns: BOOL - Dialog created
*/

if (isNil { server getVariable "QRFpos" }) exitWith {
    "There is no battle right now" call OT_fnc_notifyMinor;
    false;
};

private _place = server getVariable ["NATOattacking", ""];
private _progress = server getVariable ["QRFprogress", 0];

[
    format ["Battle of %1", _place],
    [
        [
            "SLIDER:PERCENT",
            ["Progress", "-100% is a resistance win, 100% is a NATO win"],
            [-1, 1, -1 max _progress min 1],
            true
        ]
    ],
    {
        params ["_result", "_place"];
        // The battle may have ended while the dialog was open
        if (isNil { server getVariable "QRFpos" } || { (server getVariable ["NATOattacking", ""]) isNotEqualTo _place }) exitWith {
            "That battle is already over" call OT_fnc_notifyMinor;
        };
        spawner setVariable ["QRFoverride", _result # 0, 2];
    },
    {},
    _place
] call zen_dialog_fnc_create;
