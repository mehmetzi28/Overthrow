params ["_civ", ["_rank", "PRIVATE"]];

removeAllActions _civ;
_civ removeAllEventHandlers "FiredNear";

[_civ, selectRandom OT_voices_local] remoteExecCall ["setSpeaker", 0, _civ];

_civ setSkill 0.1 + (random 0.3);
_civ setRank _rank;

// Town civilians have parts of their AI turned off, on whichever machine they were spawned
[
    _civ,
    {
        {
            _this enableAI _x;
        } forEach (missionNamespace getVariable ["OT_civDisabledAI", []]);
    }
] remoteExec ["call", 0, false];

_civ call OT_fnc_wantedSystem;

private _recruits = server getVariable ["recruits", []];
private _nameparts = [name _civ];
_nameparts append (name _civ splitString " ");

_recruits pushBack [getPlayerUID player, _nameparts, _civ, _rank, [], typeOf _civ];
server setVariable ["recruits", _recruits, true];
