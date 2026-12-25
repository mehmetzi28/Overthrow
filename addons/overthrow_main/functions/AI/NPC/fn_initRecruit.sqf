params ["_civ", ["_rank", "PRIVATE"]];

removeAllActions _civ;
_civ removeAllEventHandlers "FiredNear";

[_civ, selectRandom OT_voices_local] remoteExecCall ["setSpeaker", 0, _civ];

_civ setSkill 0.1 + (random 0.3);
_civ setRank _rank;
_civ setVariable ["NOAI", true, true];

_civ call OT_fnc_wantedSystem;

private _recruits = server getVariable ["recruits", []];
private _nameparts = [name _civ];
_nameparts append (name _civ splitString " ");

_recruits pushBack [getPlayerUID player, _nameparts, _civ, _rank, [], typeOf _civ];
server setVariable ["recruits", _recruits, true];
