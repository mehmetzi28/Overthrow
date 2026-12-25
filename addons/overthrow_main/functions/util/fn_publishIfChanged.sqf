/*
    Description:
    Sets a variable and only sends it to the other players if it is different from what was sent
    last. Use it for values that a loop sets again and again. Everything is sent again after
    5 minutes, in case something else changed the variable in between.

    Parameters:
        _namespace: OBJECT or LOCATION - What the variable is set on
        _name: STRING - Name of the variable
        _value: ANY - New value

    Usage: [server, "NATOabandoned", _abandoned] call OT_fnc_publishIfChanged;

    Returns: BOOL - Was the value sent
*/

params ["_namespace", "_name", "_value"];

if (isNil "OT_publishedValues") then {
    OT_publishedValues = createHashMap;
};

private _key = format ["%1:%2", _namespace, _name];
private _last = OT_publishedValues getOrDefault [_key, []];

if (_last isNotEqualTo [] && { (_last select 0) isEqualTo _value } && { time < (_last select 1) }) exitWith {
    _namespace setVariable [_name, _value, false];
    false;
};

// Arrays are usually changed in place, so remember a copy
OT_publishedValues set [_key, [if (_value isEqualType []) then { +_value } else { _value }, time + 300]];
_namespace setVariable [_name, _value, true];
true;
