/*
    Description:
    Handles the death of a soldier that belongs to the commander. Called by the death handler.

    Parameters:
        _unit: OBJECT - The dead soldier
        _killer: OBJECT - Who killed him

    Usage: [_me, _killer] call OT_fnc_commanderUnitKilled;

    Returns: Nothing
*/

params ["_unit", "_killer"];

if !(isServer) exitWith {};
(_unit getVariable "OT_commanderRole") params ["_role", "_site"];

switch (_role) do {
    case "leader": {
        // The papers can be taken even if the order was replaced in the meantime
        _unit setVariable ["OT_commanderPapers", server getVariable ["commanderNumber", 0], true];
        [
            _unit,
            [
                "Take the orders",
                {
                    params ["_target", "_caller"];
                    [_target, _caller] remoteExecCall ["OT_fnc_commanderTakeOrders", 2, false];
                },
                nil,
                6,
                true,
                true,
                "",
                "(_target getVariable ['OT_commanderPapers', 0]) > 0",
                4
            ]
        ] remoteExec ["addAction", 0, _unit];

        if (_site isEqualTo (spawner getVariable ["commanderOrderSite", ""])) then {
            [true] call OT_fnc_commanderEndOrder;
            "The leader is dead and the order is broken. Search his body for papers" remoteExec ["OT_fnc_notifyGood", 0, false];
        };
    };
    case "soldier": {
        private _order = server getVariable ["commanderOrder", []];
        if (_order isNotEqualTo [] && { _site isEqualTo (spawner getVariable ["commanderOrderSite", ""]) }) then {
            _order = +_order;
            // The leader is still alive
            _order set [3, ((_order select 3) - 1) max 1];
            server setVariable ["commanderOrder", _order];
        };
    };
    case "guard": {
        if (_site isEqualTo (spawner getVariable ["commanderPostSite", ""])) then {
            server setVariable ["commanderGuards", ((server getVariable ["commanderGuards", 0]) - 1) max 0];
            spawner setVariable ["commanderPostAttacked", true];
        };
    };
    case "commander": {
        if (_site isEqualTo (spawner getVariable ["commanderPostSite", ""])) then {
            [_killer] call OT_fnc_commanderDeath;
        };
    };
};
