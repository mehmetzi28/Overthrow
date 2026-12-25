/*
    Description:
    Rewards the resistance for an operation. The players who were there share the money.

    Parameters:
        _pos: ARRAY - Where it ended
        _money: NUMBER
        _town: STRING - Town that hears about it
        _support: NUMBER - Support gained there
        _resources: NUMBER - What NATO loses
        _text: STRING - What happened

    Usage: [_pos, 2500, _town, 5, 500, "NATO equipment destroyed"] call OT_fnc_operationReward;

    Returns: Nothing
*/

params ["_pos", "_money", "_town", "_support", "_resources", "_text"];

private _players = allPlayers - (entities "HeadlessClient_F");
private _near = _players select { (_x distance2D _pos) < 2000 };
if (_near isEqualTo []) then { _near = _players };
if (_near isNotEqualTo []) then {
    private _share = round (_money / count _near);
    [_share, _text] remoteExec ["OT_fnc_money", _near, false];
    10 remoteExec ["OT_fnc_influence", _near, false];
};

[_town, _support, _text] call OT_fnc_support;

// They are already below zero after a lost battle
private _current = server getVariable ["NATOresources", 0];
if (_resources > 0 && { _current > 0 }) then {
    server setVariable ["NATOresources", (_current - _resources) max 0, true];
};
