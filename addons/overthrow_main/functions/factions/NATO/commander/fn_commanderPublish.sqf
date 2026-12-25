/*
    Description:
    Updates the map markers of the commander and what every player can read about him. Has to run on
    the server, after something about him has changed.

    Parameters:
        -

    Usage: [] call OT_fnc_commanderPublish;

    Returns: Nothing
*/

if !(isServer) exitWith {};

{
    deleteMarker _x;
} forEach ["ot_commander_area", "ot_commander_text", "ot_commander_order", "ot_commander_order_text"];

private _fnc_area = {
    params ["_name", "_pos", "_radius", "_color"];
    createMarkerLocal [_name, _pos];
    _name setMarkerShapeLocal "ELLIPSE";
    _name setMarkerBrushLocal "FDiagonal";
    _name setMarkerSizeLocal [_radius, _radius];
    _name setMarkerColorLocal _color;
    _name setMarkerAlpha 0.4;
};
private _fnc_text = {
    params ["_name", "_pos", "_type", "_color", "_text"];
    createMarkerLocal [_name, _pos];
    _name setMarkerShapeLocal "ICON";
    _name setMarkerTypeLocal _type;
    _name setMarkerColorLocal _color;
    _name setMarkerText _text;
};

if ((server getVariable ["commanderPhase", 0]) isEqualTo 1) then {
    private _name = server getVariable ["commanderName", ""];
    private _post = server getVariable "commanderPost";
    private _intel = server getVariable ["commanderIntel", 0];

    if (_intel >= 3) then {
        ["ot_commander_text", _post, "mil_objective", "ColorRed", format ["Colonel %1", _name]] call _fnc_text;
    } else {
        private _radius = [3000, 1500, 700] select _intel;
        // Keep the same area until something changes, or comparing two would give him away
        private _center = server getVariable ["commanderArea", []];
        if (_center isEqualTo []) then {
            _center = _post getPos [random (_radius * 0.8), random 360];
            _center set [2, 0];
            server setVariable ["commanderArea", _center];
        };
        ["ot_commander_area", _center, _radius, "ColorRed"] call _fnc_area;
        ["ot_commander_text", _center, "mil_unknown", "ColorRed", format ["Colonel %1 is somewhere here", _name]] call _fnc_text;
    };

    private _order = server getVariable ["commanderOrder", []];
    if (_order isNotEqualTo []) then {
        _order params ["_type", "_pos", "_town"];
        // These walk around the town
        if (_type in [0, 3]) then { _pos = server getVariable _town };
        ["ot_commander_order", _pos, 300, "ColorOrange"] call _fnc_area;
        ["ot_commander_order_text", _pos, "mil_warning", "ColorOrange", ["Night watch", "Snipers", "Roadblock", "Crackdown"] select _type] call _fnc_text;
    };
};

// Only sent when something happens, not after every kill
server setVariable ["commanderFile", server getVariable ["commanderFile", [0, 0, 0, 0, 0]], true];
[] remoteExec ["OT_fnc_commanderBriefing", 0, false];
