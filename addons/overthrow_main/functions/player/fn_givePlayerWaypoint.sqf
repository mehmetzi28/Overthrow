params ["_target", "_destpos", ["_txt", ""], ["_radius", 5]];

while { (waypoints group _target) isNotEqualTo [] } do {
    deleteWaypoint ((waypoints group _target) select 0);
};
(group _target) addWaypoint [ASLToAGL (getPosASL player), 0];
private _wp = (group player) addWaypoint [_destpos, 15];
OT_missionMarker = _destpos;
OT_missionMarkerText = _txt;

[_target, _radius, _destpos] spawn {
    params ["_target", "_radius", "_destpos"];
    // The marker is removed or moved when the waypoint is cleared or replaced
    private _isCurrent = { !isNil "OT_missionMarker" && { OT_missionMarker isEqualTo _destpos } };
    waitUntil {
        sleep 1;
        !(call _isCurrent) || { (player distance _destpos) <= _radius };
    };
    if (call _isCurrent) then {
        while { (waypoints group _target) isNotEqualTo [] } do {
            deleteWaypoint ((waypoints group _target) select 0);
        };
        OT_missionMarker = nil;
    };
};

_wp;
