/*
    Description:
    Lets the player choose an operation. Runs on the machine of the player.

    Parameters:
        -

    Usage: [] call OT_fnc_operationMenu;

    Returns: Nothing
*/

private _fnc_request = {
    params ["_type"];
    "Looking for a suitable place..." call OT_fnc_notifyMinor;
    [_type, player] remoteExec ["OT_fnc_operationRequest", 2, false];
};

[
    "<t align='center' size='1.4'>Operations</t><br/><br/><t align='center' size='0.8'>Each one takes place within a few kilometers and is marked on the map while you track it. Up to two can run at the same time.</t>",
    ["Ambush a supply convoy", _fnc_request, ["convoy"]],
    ["Rescue prisoners", _fnc_request, ["rescue"]],
    ["Sabotage NATO equipment", _fnc_request, ["sabotage"]],
    ["Cancel", {}]
] call OT_fnc_playerDecision;
