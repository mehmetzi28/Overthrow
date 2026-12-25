/*
    Description:
    Plans a prisoner rescue: the camp, the safe house and what the players are told.

    Parameters:
        _op: HASHMAP - Operation
        _anchor: ARRAY - Position to stay close to

    Returns: BOOL - Was there a suitable place
*/

params ["_op", "_anchor"];

private _pos = [_anchor] call OT_fnc_operationFindSite;
if (_pos isEqualTo []) exitWith { false };

// The closest town that isn't right next to the camp, preferably one that the resistance holds
private _abandoned = server getVariable ["NATOabandoned", []];
private _region = _pos call OT_fnc_getRegion;
private _towns = [];
{
    private _townPos = server getVariable _x;
    private _distance = _townPos distance2D _pos;
    if (_distance > 800 && { _distance < 6000 } && { [_townPos, _region] call OT_fnc_regionIsConnected }) then {
        if !(_x in _abandoned) then { _distance = _distance + 1500 };
        _towns pushBack [_distance, _x];
    };
} forEach OT_allTowns;
if (_towns isEqualTo []) exitWith { false };
_towns sort true;
private _town = (_towns select 0) select 1;

private _destination = _town call OT_fnc_getRandomRoadPosition;
if (_destination isEqualTo [] || { surfaceIsWater _destination }) then { _destination = +(server getVariable _town) };
_destination set [2, 0];

private _amount = 2 + round (random 1);
_op set ["pos", _pos];
_op set ["amount", _amount];
_op set ["destination", _destination];
_op set ["destinationTown", _town];
_op set ["title", format ["Free the prisoners near %1", _pos call OT_fnc_nearestTown]];
_op set [
    "description",
    format [
        "NATO holds %1 people from %2 in a camp in the open. They will be taken away in about 8 hours.<br/><br/>Goal: get past the guards, use 'Free the prisoners' on one of them and bring the survivors to the safe house in %3. Both places are marked on your map.<br/><br/>They follow whoever freed them and get into the same vehicle, so bring one with %1 free seats. Somebody else can take over at any time. The guards don't shoot at them on purpose, but watch your fire.<br/><br/>Reward: $1000 and +5 support for each survivor. Players who are there share the money",
        _amount,
        _pos call OT_fnc_nearestTown,
        _town
    ]
];
_op set [
    "icons",
    [
        ["camp", _pos, "mil_objective", "ColorOrange", "Prison camp"],
        ["safehouse", _destination, "mil_end", "ColorGreen", "Safe house"]
    ]
];
true;
