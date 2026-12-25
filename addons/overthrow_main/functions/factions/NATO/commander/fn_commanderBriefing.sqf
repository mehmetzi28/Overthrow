/*
    Description:
    Writes what is known about the commander into the briefing on the map. Has to run on the machine
    of the player.

    Parameters:
        -

    Usage: [] call OT_fnc_commanderBriefing;

    Returns: Nothing
*/

if (!hasInterface || { isNull player } || { isNil "server" }) exitWith {};
if ((["ot_commander", 1] call BIS_fnc_getParamValue) isEqualTo 0) exitWith {};

if (player diarySubjectExists "OT_commander") then {
    player removeDiarySubject "OT_commander";
};

private _phase = server getVariable ["commanderPhase", 0];
if (_phase isEqualTo 0) exitWith {};

player createDiarySubject ["OT_commander", "NATO Commander"];
private _name = server getVariable ["commanderName", ""];

if (_phase isEqualTo 2) exitWith {
    player createDiaryRecord ["OT_commander", ["Situation", format ["Colonel %1 is dead. NATO will send somebody else sooner or later.", _name]]];
};

// The record that is added last is at the top
player createDiaryRecord [
    "OT_commander",
    [
        "How this works",
        "The commander answers the way you fight most often with an order. Fight differently and his next order will be different, so you can also mislead him.<br/><br/>"
            + "Each order costs NATO resources. Kill the leader of the men who carry it out to break it, then search his body for papers.<br/><br/>"
            + "Each of the first three papers makes the search area on the map smaller. You can also look for him without any.<br/><br/>"
            + "If you attack his command post and leave while he is alive, he moves somewhere else."
    ]
];

(server getVariable ["commanderFile", [0, 0, 0, 0, 0]]) params ["_night", "_range", "_vehicles", "_towns", "_total"];
private _fnc_percent = {
    params ["_amount"];
    round ((_amount / (_total max 1)) * 100);
};
player createDiaryRecord [
    "OT_commander",
    [
        "His file on you",
        format [
            "Soldiers lost to the resistance: %1<br/><br/>At night: %2%6<br/>From more than 300 m away: %3%6<br/>In or from vehicles: %4%6<br/>In towns: %5%6",
            _total,
            [_night] call _fnc_percent,
            [_range] call _fnc_percent,
            [_vehicles] call _fnc_percent,
            [_towns] call _fnc_percent,
            "%"
        ]
    ]
];

private _text = format ["Colonel %1 commands the hunt for the resistance.<br/>Papers captured: %2 of 3<br/><br/>", _name, server getVariable ["commanderIntel", 0]];
private _order = server getVariable ["commanderOrder", []];
if (_order isEqualTo []) then {
    _text = _text + "He has given no order at the moment.";
} else {
    _order params ["_type", "", "_town"];
    private _description = [
        "Night watch near %1<br/><br/>A patrol with night vision circles the town and fires flares after dark. It sees less by day.",
        "Snipers near %1<br/><br/>They lie on high ground outside the town. Stay in cover, go around them and attack from behind.",
        "Roadblock near %1<br/><br/>Heavy weapons cover the road and everybody who passes is searched. Leave the road and come from the side.",
        "Crackdown in %1<br/><br/>A squad patrols the streets. The town becomes more stable for NATO as long as they are there."
    ] select _type;
    _text = _text + "<font color='#ff9933'>Current order:</font> " + format [_description, _town];
};
player createDiaryRecord ["OT_commander", ["Situation", _text]];
