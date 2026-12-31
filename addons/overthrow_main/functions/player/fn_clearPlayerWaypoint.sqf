OT_missionMarker = nil;
OT_trackedJob = "";
while { (waypoints group player) isNotEqualTo [] } do {
    deleteWaypoint ((waypoints group player) select 0);
};
