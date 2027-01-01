/*
    Description:
    Once per hour, brings wood, steel and plastic from the businesses of the resistance to the
    factory. What is picked up now arrives an hour later. The trucks aren't shown, AI drivers get
    stuck too often on long routes.

    Only as much is brought as the queue needs, and always enough for a stock of 200, so that the
    rest can still be sold. Transport costs $1 per piece. Called by the resistance loop on the server.

    Usage: [] call OT_fnc_factorySupply;

    Returns: Nothing
*/

private _owned = server getVariable ["GEURowned", []];
if !("Factory" in _owned) exitWith {};

private _names = createHashMapFromArray [["OT_Wood", "wood"], ["OT_Steel", "steel"], ["OT_Plastic", "plastic"]];

// Deliver what was picked up an hour ago
private _transit = server getVariable ["factoryTransit", []];
if (_transit isNotEqualTo []) then {
    private _container = [] call OT_fnc_factoryContainer;
    if (isNull _container) exitWith {
        ["Factory has no room to place container, please clear marker area"] call OT_fnc_factoryProblem;
    };
    private _text = [];
    {
        _x params ["_cls", "_amount"];
        _container addItemCargoGlobal [_cls, _amount];
        _text pushBack format ["%1 x %2", _amount, _names getOrDefault [_cls, _cls]];
    } forEach _transit;
    _transit = [];
    server setVariable ["factoryTransit", [], true];
    format ["Delivered to the factory: %1", _text joinString ", "] remoteExec ["OT_fnc_notifyMinor", 0, false];
};

// The last delivery is still waiting for a container
if (_transit isNotEqualTo []) exitWith {};
if !(server getVariable ["factorySupply", true]) exitWith {};

// How much is missing
private _missing = createHashMapFromArray [["OT_Wood", 0], ["OT_Steel", 0], ["OT_Plastic", 0]];
{
    _x params ["_cls", "_amount"];
    private _recipe = _cls call OT_fnc_factoryRecipe;
    if (_recipe isEqualTo []) then { continue };
    {
        _missing set [_x, (_missing get _x) + (_amount * (_recipe select (3 + _forEachIndex)))];
    } forEach ["OT_Wood", "OT_Steel", "OT_Plastic"];
} forEach (server getVariable ["factoryQueue", []]);
{
    _missing set [_x, ((_missing get _x) max 200) - ([_x, OT_factoryPos] call OT_fnc_countInCargoContainers)];
} forEach ["OT_Wood", "OT_Steel", "OT_Plastic"];

private _load = createHashMap;
{
    private _data = _x call OT_fnc_getBusinessData;
    private _pos = _data param [0, []];
    private _output = _data param [3, ""];
    private _wanted = _missing getOrDefault [_output, 0];
    if (_wanted <= 0) then { continue };

    private _amount = floor (_wanted min ([_output, _pos] call OT_fnc_countInCargoContainers) min ([] call OT_fnc_resistanceFunds));
    if (_amount <= 0) then { continue };
    if !([_output, _amount, _pos] call OT_fnc_takeFromCargoContainers) then { continue };

    [-_amount] call OT_fnc_resistanceFunds;
    _missing set [_output, _wanted - _amount];
    _load set [_output, (_load getOrDefault [_output, 0]) + _amount];
} forEach (_owned - ["Factory"]);

if (count _load > 0) then {
    // Arrays instead of a hashmap, because this is saved with the campaign
    private _list = [];
    { _list pushBack [_x, _y] } forEach _load;
    server setVariable ["factoryTransit", _list, true];
};
