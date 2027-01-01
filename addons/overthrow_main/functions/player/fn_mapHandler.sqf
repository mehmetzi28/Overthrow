if !(visibleMap || visibleGPS) exitWith {};

disableSerialization;
params ["_mapCtrl"];

private _vehs = [];

//Draw markers for all players on foot, else save as vehicle to draw - Mission Parameter
if (OT_showPlayerMarkers) then {
    {
        private _veh = vehicle _x;
        if (_veh isEqualTo _x) then {
            _mapCtrl drawIcon [
                "iconMan",
                [[0, 0.2, 0, 1], [0, 0.5, 0, 1]] select captive _x,
                getPosASL _x,
                24,
                24,
                getDir _x,
                name _x
            ];
        } else {
            _vehs pushBackUnique _veh;
        };
    } forEach (allPlayers - (entities "HeadlessClient_F"));
};

//Draw indepenent units
private _grpUnits = groupSelectedUnits player;
{
    if (!(isPlayer _x) && { (_x getVariable ["polgarrison", ""]) isEqualTo "" }) then {
        private _veh = vehicle _x;
        //If unit is on foot draw unit, else save as vehicle to draw
        if (_veh isEqualTo _x) then {
            private _visPos = getPosASL _x;
            if (leader _x isEqualTo player) then {
                //Draw selected unit planned route
                expectedDestination _x params ["_destpos", "_planning"];
                if (_planning == "LEADER PLANNED") then {
                    _mapCtrl drawLine [
                        _visPos,
                        _destpos,
                        [0, 0.5, 0, 1]
                    ];
                    _mapCtrl drawIcon [
                        "\A3\ui_f\data\map\groupicons\waypoint.paa",
                        [0, 0.5, 0, 1],
                        _destpos,
                        24,
                        24,
                        0
                    ];
                };
                //Draw circle on currently selected units
                if (_x in _grpUnits) then {
                    _mapCtrl drawIcon [
                        "\A3\ui_f\data\igui\cfg\islandmap\iconplayer_ca.paa",
                        [0, 0.5, 0, 1],
                        _visPos,
                        24,
                        24,
                        0
                    ];
                };
            };
            //Draw unit
            _mapCtrl drawIcon [
                "iconMan",
                [0, 0.5, 0, 1],
                _visPos,
                24,
                24,
                getDir _x
            ];
        } else {
            _vehs pushBackUnique _veh;
        };
    };
} forEach (units independent);

//Draw captive units
{
    if (captive _x) then {
        _mapCtrl drawIcon [
            "iconMan",
            [0, 0.2, 0, 1],
            getPosASL _x,
            24,
            24,
            getDir _x
        ];
    };
} forEach (units civilian);

//Draw player vehicles on map only
if (visibleMap) then {
    {
        private _pos = getPosASL _x;
        if (_pos distance2D player < 1200) then {
            private _passengers = "";
            private _color = [0, 0.5, 0, 1];
            {
                if (isPlayer _x && (_x isNotEqualTo player)) then {
                    _passengers = format ["%1 %2", _passengers, name _x];
                };
                if !(captive _x) then { _color = [0, 0.2, 0, 1] };
            } forEach (crew _x);

            _mapCtrl drawIcon [
                getText (configOf _x >> "icon"),
                _color,
                _pos,
                24,
                24,
                getDir _x,
                _passengers
            ];
        };
    } forEach (_vehs);
};

//Draw NATO Mortars
private _mortars = spawner getVariable ["NATOmortars", []];
{
    _mapCtrl drawIcon [
        "\A3\ui_f\data\map\markers\nato\b_mortar.paa",
        [0, 0.3, 0.59, (2000 - (_x select 1)) / 2000],
        _x select 2,
        24,
        24,
        0,
        ""
    ];
} forEach (_mortars);

//Draw known Radar hits
{
    private _i = "\A3\ui_f\data\map\markers\nato\b_air.paa";
    if (_x isKindOf "Plane") then { _i = "\A3\ui_f\data\map\markers\nato\b_plane.paa" };
    if ((_x isKindOf "UAV") || (typeOf _x isEqualTo OT_NATO_Vehicles_ReconDrone)) then { _i = "\A3\ui_f\data\map\markers\nato\b_uav.paa" };
    _mapCtrl drawIcon [
        _i,
        [0, 0.3, 0.59, 1],
        getPosASL _x,
        30,
        30,
        0
    ];
} forEach (OT_mapcache_radar);

//Draw enemy groups on map - Mission Parameter
if (OT_showEnemyGroups) then {
    // Checking what is known about every enemy group is slow, so only do it once a second
    if (time > (missionNamespace getVariable ["OT_mapcache_enemiesExpire", -1])) then {
        OT_mapcache_enemiesExpire = time + 1;
        OT_mapcache_enemies = [];
        {
            _x params ["_side", "_red", "_green", "_blue"];
            {
                private _u = leader _x;
                if (!alive _u) then {
                    private _units = units _x;
                    private _i = _units findIf { alive _x };
                    _u = if (_i isEqualTo -1) then { objNull } else { _units # _i };
                };
                if (isNull _u) then { continue };

                private _ka = independent knowsAbout _u;
                if (_ka <= 2) then { continue };

                private _approxPos = player getHideFrom _u;
                if (_approxPos isEqualTo [0, 0, 0]) then { continue };

                OT_mapcache_enemies pushBack [
                    "\A3\ui_f\data\map\markers\nato\b_inf.paa",
                    [_red, _green, _blue, (_ka - 2) min 1],
                    _approxPos,
                    30,
                    30,
                    0
                ];
            } forEach (groups _side);
        } forEach [[blufor, 0, 0.3, 0.6], [opfor, 0.5, 0, 0]];
    };
    {
        _mapCtrl drawIcon _x;
    } forEach OT_mapcache_enemies;
};

//Only the job that this player tracks is on the map
private _tracked = missionNamespace getVariable ["OT_trackedJob", ""];

//Operations have real markers. They are invisible for everyone until they are made visible here
private _markers = [];
if (_tracked isNotEqualTo "") then {
    _markers = spawner getVariable [format ["OT_jobMarkers%1", _tracked], []];
};
{
    if !(_x in _markers) then { _x setMarkerAlphaLocal 0 };
} forEach OT_mapcache_shownMarkers;
{
    if (markerAlpha _x < 1) then { _x setMarkerAlphaLocal 1 };
} forEach _markers;
OT_mapcache_shownMarkers = +_markers;

//Draw the job, its name only when zoomed in a bit
{
    _x params ["_id", "_pos", "_title", "_radius"];
    if (_id isNotEqualTo _tracked) then { continue };
    if (_radius > 0) then {
        _mapCtrl drawEllipse [
            _pos,
            _radius,
            _radius,
            0,
            [1, 0.6, 0, 0.6],
            "\A3\ui_f\data\map\markerbrushes\fdiagonal_ca.paa"
        ];
    };
    _mapCtrl drawIcon [
        "\A3\ui_f\data\map\markers\military\objective_CA.paa",
        [1, 0.6, 0, 1],
        _pos,
        24,
        24,
        0,
        ["", _title] select (ctrlMapScale _mapCtrl < 0.3),
        1,
        0.04,
        "RobotoCondensed",
        "right"
    ];
} forEach OT_mapcache_jobs;

//If zoomed in draw shop, owned properties, faction rep, corpse cache and vehicle cache
private _scale = ctrlMapScale _mapCtrl;
if (_scale < 0.1) then {
    private _mousepos = [0, 0, 0];
    private _drawDist = 0;
    if !(visibleMap) then {
        _mousepos = getPos player;
        _drawDist = 1000;
    } else {
        _mousepos = _mapCtrl ctrlMapScreenToWorld getMousePosition;
        _drawDist = 3000;
    };

    //Make shop markers visible, only touching them when the zoom has changed
    if (_scale isNotEqualTo (missionNamespace getVariable ["OT_mapcache_shopScale", -1])) then {
        {
            _x setMarkerAlphaLocal 1;
            _x setMarkerSizeLocal [(0.1 / _scale), (0.1 / _scale)];
        } forEach (OT_allShopMarkers);
        OT_mapcache_shopScale = _scale;
    };

    //Draw owned properties
    {
        if (((_x select 2) distance2D _mousepos) < _drawDist) then {
            _mapCtrl drawIcon [
                _x select 0,
                _x select 1,
                _x select 2,
                (_x select 3) / _scale,
                (_x select 4) / _scale,
                _x select 5
            ];
        };
    } forEach (OT_mapcache_properties);

    //Draw faction reps and Gun dealers
    {
        if (((_x select 2) distance2D _mousepos) < _drawDist) then {
            _mapCtrl drawIcon [
                _x select 0,
                _x select 1,
                _x select 2,
                (_x select 3) / _scale,
                (_x select 4) / _scale,
                _x select 5
            ];
        };
    } forEach (OT_mapcache_factions);

    if (visibleMap) then {
        //Draw corpse markers
        {
            if (((_x select 2) distance2D _mousepos) < _drawDist) then {
                _mapCtrl drawIcon [
                    _x select 0,
                    _x select 1,
                    _x select 2,
                    (_x select 3) / _scale,
                    (_x select 4) / _scale,
                    _x select 5
                ];
            };
        } forEach (OT_mapcache_bodies);

        //Draw owned vehicle map cache
        {
            if (((_x select 2) distance2D _mousepos) < _drawDist) then {
                if ((_x select 3) < 1) then {
                    _mapCtrl drawIcon [
                        _x select 0,
                        _x select 1,
                        _x select 2,
                        (_x select 3) / _scale,
                        (_x select 4) / _scale,
                        _x select 5
                    ];
                } else {
                    _mapCtrl drawIcon _x;
                };
            };
        } forEach (OT_mapcache_vehicles);
    };
} else {
    //hide shop markers
    if ((missionNamespace getVariable ["OT_mapcache_shopScale", -1]) isNotEqualTo 0) then {
        {
            _x setMarkerAlphaLocal 0;
        } forEach (OT_allShopMarkers);
        OT_mapcache_shopScale = 0;
    };
};

//Draw QRF regions
private _qrf = server getVariable "QRFpos";
if (!isNil "_qrf") then {
    private _progress = server getVariable ["QRFprogress", 0];
    if (_progress != 0) then {
        _mapCtrl drawEllipse [
            _qrf,
            100,
            100,
            0,
            [
                parseNumber (_progress > 0),
                parseNumber (_progress < 0),
                1,
                abs _progress
            ],
            "\A3\ui_f\data\map\markerbrushes\fdiagonal_ca.paa"
        ];
        _mapCtrl drawEllipse [
            _qrf,
            200,
            200,
            0,
            [
                0,
                parseNumber (_progress < 0),
                parseNumber (_progress > 0),
                abs _progress
            ],
            "\A3\ui_f\data\map\markerbrushes\bdiagonal_ca.paa"
        ];
    };
};

//Draw no-fly zones if player is in the air
if (((getPos player) select 2) > 30) then {
    private _abandoned = server getVariable ["NATOabandoned", []];
    {
        if !(_x in _abandoned) then {
            _mapCtrl drawEllipse [
                server getVariable _x,
                2000,
                2000,
                0,
                [1, 0, 0, 1],
                "\A3\ui_f\data\map\markerbrushes\bdiagonal_ca.paa"
            ];
        };
    } forEach (OT_allAirports);
    private _attack = server getVariable ["NATOattacking", ""];
    if (_attack != "") then {
        _mapCtrl drawEllipse [
            server getVariable [_attack, [0, 0]],
            2000,
            2000,
            0,
            [1, 0, 0, 1],
            "\A3\ui_f\data\map\markerbrushes\bdiagonal_ca.paa"
        ];
    };
};

//Draw resistance radar coverage
if (_scale > 0.16) then {
    {
        _mapCtrl drawEllipse [
            _x,
            2500,
            2500,
            0,
            [0, 0.7, 0, 0.4],
            "\A3\ui_f\data\map\markerbrushes\fdiagonal_ca.paa"
        ];
    } forEach (spawner getVariable ["GUERradarPositions", []]);
};
