/*
	Description:
	Picks the player who gets the new game / load game dialog. Runs on the server.
	The host always gets it on a player-hosted game, otherwise the first to ask does.

	Parameters:
		_this # 0: OBJECT - Player asking to start the campaign

	Usage: [player] remoteExecCall ["OT_fnc_claimStart", 2, false];
*/

if (!isServer) exitWith {};

params [["_player", objNull, [objNull]]];

if (hasInterface) then { _player = player };

if (isNull (server_nosave getVariable ["starter", objNull])) then {
    server_nosave setVariable ["starter", _player, true];
};
