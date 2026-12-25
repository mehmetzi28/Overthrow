/*
    Description:
    Sends a new commander and sets up his command post. Has to run on the server.

    Parameters:
        -

    Usage: [] call OT_fnc_commanderArrive;

    Returns: BOOL - Was there a place for his command post
*/

private _pos = [] call OT_fnc_commanderFindPost;
if (_pos isEqualTo []) exitWith { false };

private _names = ["Harrow", "Voss", "Marlowe", "Kessler", "Ashdown", "Brandt", "Calder", "Rourke", "Thorne", "Lindqvist", "Sterling", "Varga"];
private _name = selectRandom (_names - [server getVariable ["commanderName", ""]]);
private _number = (server getVariable ["commanderNumber", 0]) + 1;
private _diff = server getVariable ["OT_difficulty", 1];

server setVariable ["commanderName", _name, true];
server setVariable ["commanderNumber", _number, true];
server setVariable ["commanderPost", _pos];
server setVariable ["commanderGuards", (6 + _number + (_diff * 2)) min 14];
server setVariable ["commanderIntel", 0, true];
server setVariable ["commanderOrder", [], true];
server setVariable ["commanderLastOrder", -1];
server setVariable ["commanderTimer", 600];
server setVariable ["commanderPhase", 1, true];
spawner setVariable ["commanderPostAttacked", false];

["commanderPostSite", _pos, OT_fnc_commanderSpawnPost, []] call OT_fnc_commanderAddSite;
[] call OT_fnc_commanderPublish;

format ["NATO has sent Colonel %1 to deal with the resistance", _name] remoteExec ["OT_fnc_notifyBig", 0, false];
format ["Colonel %1 is keeping a file on how you fight. Open the map and select 'NATO Commander' to read what is known about him", _name] remoteExec ["OT_fnc_notifyMinor", 0, false];
diag_log format ["Overthrow: Commander %1 arrived, command post at %2", _name, _pos];

true;
