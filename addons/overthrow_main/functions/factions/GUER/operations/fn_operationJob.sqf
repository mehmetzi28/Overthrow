/*
    Description:
    Describes an operation the way the job system expects it. Called by OT_fnc_assignJob.

    Parameters:
        _id: STRING - ID of the operation

    Returns: ARRAY - Job, see the files in the missions folder
*/

params ["_id"];

private _op = OT_operations get _id;
[
    [_op get "title", _op get "description"],
    _op get "pos",
    {
        // Everything is spawned later, see OT_fnc_operationUpdate
        true;
    },
    {
        //Fail check, the status was updated by the success check just before
        params ["_id"];
        ((OT_operations get _id) get "status") isEqualTo "fail";
    },
    {
        //Success check, every 2 seconds
        params ["_id"];
        [_id] call OT_fnc_operationUpdate;
        ((OT_operations get _id) get "status") isEqualTo "success";
    },
    {
        params ["_id", "_wassuccess"];
        [_id, _wassuccess] call OT_fnc_operationEnd;
    },
    [_id]
];
