//This code is called by the gun dealer or faction rep to retrieve the description and parameters of the mission
params ["_id", "_jobparams"];
_jobparams params ["_faction"];

private _factionName = server getVariable format ["factionname%1", _faction];
private _startpos = getPos player;

//Here is where we might randomize the parameters a bit
//Find a town to pick them up in, and another one to take them to
private _from = [_startpos] call OT_fnc_getDeliveryDestination;
if (_from isEqualTo []) exitWith { [] };
_from params ["_pickupTown", "_pickup"];
private _to = [_pickup, _pickupTown] call OT_fnc_getDeliveryDestination;
if (_to isEqualTo []) exitWith { [] };
_to params ["_destinationTown", "_destination"];

//Give our VIP an identity
private _identity = call OT_fnc_randomLocalIdentity;
_identity pushBack (selectRandom OT_voices_local);

private _firstname = OT_firstNames_local # (_identity # 2 # 0);
private _lastname = OT_lastNames_local # (_identity # 2 # 1);
private _fullname = format ["%1 %2", _firstname, _lastname];

private _params = [_faction, _pickup, _destination, _identity, _id];
private _markerPos = _pickup;

//Build a mission description and title
private _description = format ["Our operative %1 needs a ride from %2 to %3. They are of local descent, so you should have no problems passing through NATO checkpoints unnoticed.", _fullname, _pickupTown, _destinationTown];
private _title = format ["Operative transport for %1", _factionName];
private _steps = [
    format ["Pick up %1 at the marker in %2. They join your squad and wait there, so order them to follow you", _firstname, _pickupTown],
    format ["Take them to %1. The marker moves there once you have met them", _destinationTown],
    "Have them get out of the vehicle within 50 m of the marker"
];
private _reward = format ["$250, +5 standing with %1", _factionName];
private _fails = format ["%1 dies. Failing costs 10 standing with %2", _firstname, _factionName];

//The data below is what is returned to the gun dealer/faction rep, _markerPos is where to put the mission marker, the code in {} brackets is the actual mission code, only run if the player accepts
[
    [_title, _description, _steps, _reward, _fails],
    _markerPos,
    {
        params ["", "_pickup", "", "_identity"];

        //Spawn the dude
        private _civ = (group player) createUnit [OT_civType_gunDealer, _pickup, [], 0, "NONE"];
        _civ setVariable ["notalk", true, true]; //Tells Overthrow this guy cannot be recruited etc

        [_civ, _identity] call OT_fnc_applyIdentity;

        //Make sure hes in our group
        [_civ] joinSilent nil;
        [_civ] joinSilent (group player);
        commandStop _civ;

        //And not wanted
        _civ setCaptive true;
        _civ addItem "ItemRadio";

        //Save him for access later
        _this pushBack _civ;
        true;
    },
    {
        //Fail check...
        //If target is dead
        params ["", "", "", "", "", "_civ"];
        !alive _civ;
    },
    {
        //Success Check
        params ["", "", "_destination", "", "_id", "_civ"];
        if (!alive _civ) exitWith { false };
        //The player gets a new group after respawning, so take the operative along
        if (alive player && { group _civ isNotEqualTo group player }) then {
            [_civ] joinSilent (group player);
        };
        if !(isNull ([_civ, 15] call OT_fnc_jobNearestPlayer)) then {
            [_id, "Take the operative to the marker and have them get out", _destination] call OT_fnc_jobUpdate;
        };
        //near the destination and not in a vehicle
        ((_civ distance _destination) < 50) && isNull objectParent _civ;
    },
    {
        //Cleanup
        params ["_faction", "", "", "", "", "_civ", "_wassuccess"];

        private _group = createGroup civilian;
        [_civ] joinSilent nil;
        [_civ] joinSilent _group;
        [_group] call OT_fnc_cleanup;

        if (_wassuccess) then {
            [
                {
                    params ["_faction"];
                    private _factionName = server getVariable format ["factionname%1", _faction];
                    format ["Incoming message from %1: Thank you for delivering our operative. (+5 %1)", _factionName] remoteExec ["OT_fnc_notifyMinor", 0, false];
                    server setVariable [format ["standing%1", _faction], (server getVariable [format ["standing%1", _faction], 0]) + 5, true];
                    [250] call OT_fnc_money;
                },
                [_faction],
                2
            ] call CBA_fnc_waitAndExecute;
        } else {
            private _factionName = server getVariable format ["factionname%1", _faction];
            format ["Incoming message from %1: What happened?!? (-10 %1)", _factionName] remoteExec ["OT_fnc_notifyMinor", 0, false];
            server setVariable [format ["standing%1", _faction], (server getVariable [format ["standing%1", _faction], 0]) - 10, true];
        };
    },
    _params
];
