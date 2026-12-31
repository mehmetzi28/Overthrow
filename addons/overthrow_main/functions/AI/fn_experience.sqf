private _who = _this select 0;
private _xp = _who getVariable ["OT_xp", 0];
if (count _this > 1) then {
    private _amount = _this select 1;
    // Only recruits have ranks
    if !(isPlayer _who) then {
        _who setVariable ["OT_xp", _xp + _amount, true];
    };
};
_xp;
