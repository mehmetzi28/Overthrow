/*
    Description:
    Freezes civilians that are far away from every player, recruit and squad, and wakes them up
    when somebody comes closer. Frozen civilians cost almost no performance. Only groups with the
    OT_canFreeze variable are affected. Runs regularly on the server.

    Parameters:
        -

    Usage: [] call OT_fnc_freezeCivilians;

    Returns: Nothing
*/

if (OT_civFreezeDistance <= 0) exitWith {};

// Kept up to date by OT_fnc_inSpawnDistance
private _tracked = (OT_trackedUnitCache # 0) select { !isNull _x };
if (_tracked isEqualTo []) exitWith {};

{
    if (_x getVariable ["OT_canFreeze", false]) then {
        private _leader = leader _x;
        private _frozen = _x getVariable ["OT_isFrozen", false];
        // Wake up a bit closer than where they freeze, so they don't switch back and forth
        private _distance = OT_civFreezeDistance + ([50, 0] select _frozen);
        private _freeze = !isNull _leader && { (_tracked findIf { (_x distance _leader) < _distance }) isEqualTo -1 };
        if (_freeze isNotEqualTo _frozen) then {
            _x setVariable ["OT_isFrozen", _freeze, false];
            {
                _x enableSimulationGlobal !_freeze;
            } forEach (units _x);
        };
    };
} forEach (groups civilian);
