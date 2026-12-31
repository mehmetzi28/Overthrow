/*
    Description:
    Prepares a job and offers it to the player, who can accept it or ask for another one.

    Parameters:
        _id: STRING - ID of the job
        _params: ARRAY - Passed to the job
        _code: CODE - Returns the job, see the files in the missions folder
        _expiry: NUMBER - Hours in the game until it expires, 0 if it doesn't
        _type: STRING - Who offers it: "resistance", "faction", "shop" or "gang"

    Usage: [_id, _params, _jobcode, 6, "shop"] call OT_fnc_jobShowOffer;

    Returns: BOOL - False if the job couldn't find a place, so another one should be tried
*/

params ["_id", "_params", "_code", "_expiry", "_type"];

OT_jobsOffered pushBack _id;
private _job = [_id, _params] call _code;
if (isNil "_job" || { _job isEqualTo [] }) exitWith { false };

OT_jobShowing = _job;
OT_jobShowingID = _id;
OT_jobShowingExpiry = _expiry;
OT_jobShowingType = _type;

// What is left of the last job with this ID would be shown in the offer
[_id] call OT_fnc_jobReset;

createDialog "OT_dialog_joboffer";
disableSerialization;
((findDisplay 8000) displayCtrl 1199) ctrlSetStructuredText parseText ([_id, _job, _expiry * 60] call OT_fnc_jobBriefing);
true;
