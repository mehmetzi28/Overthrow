/*
    Description:
    Plans a sabotage: the target, a box with explosives nearby and what the players are told.

    Parameters:
        _op: HASHMAP - Operation
        _anchor: ARRAY - Position to stay close to

    Returns: BOOL - Was there a suitable place
*/

params ["_op", "_anchor"];

private _pos = [_anchor] call OT_fnc_operationFindSite;
if (_pos isEqualTo []) exitWith { false };

// On the side the player comes from
private _cache = [];
private _dir = _pos getDir _anchor;
{
    private _p = _pos getPos [350, _dir + _x];
    if (!surfaceIsWater _p && { (_p nearRoads 15) isEqualTo [] } && { ((surfaceNormal _p) select 2) > 0.85 }) exitWith {
        _cache = [_p select 0, _p select 1, 0];
    };
} forEach [0, 20, -20, 40, -40, 60, -60, 90, -90, 180];
if (_cache isEqualTo []) exitWith { false };

(selectRandom [
    ["B_Truck_01_fuel_F", "fuel truck"],
    ["B_Truck_01_ammo_F", "ammunition truck"],
    [OT_NATO_Vehicle_PoliceHeli, "helicopter"],
    [selectRandom OT_NATO_Vehicles_APC, "armored vehicle"]
]) params ["_class", "_name"];

_op set ["pos", _pos];
_op set ["cache", _cache];
_op set ["class", _class];
_op set ["title", format ["Destroy the %1 near %2", _name, _pos call OT_fnc_nearestTown]];
_op set [
    "description",
    format [
        "A NATO %1 has broken down near %2 and is under guard until it is repaired, in about 8 hours. It can't be driven away.<br/><br/>Goal: destroy it. How is up to you, sneak in or fight.<br/><br/>We have hidden a box with two explosive charges and a clacker nearby. The box and the %1 are marked on your map.<br/><br/>Reward: $2500, +5 support, and NATO loses resources. Players who are there share the money",
        _name,
        _pos call OT_fnc_nearestTown
    ]
];
_op set [
    "icons",
    [
        ["target", _pos, "mil_destroy", "ColorOrange", format ["Broken down %1", _name]],
        ["cache", _cache, "mil_box", "ColorGreen", "Explosives"]
    ]
];
true;
