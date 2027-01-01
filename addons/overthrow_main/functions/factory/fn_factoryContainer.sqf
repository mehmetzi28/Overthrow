/*
    Description:
    Returns the container closest to the factory, and places one if there is none. Only on the server.

    Usage: [] call OT_fnc_factoryContainer;

    Returns: OBJECT - objNull if there is no room for one
*/

private _container = OT_factoryPos nearestObject OT_item_CargoContainer;
if (!isNull _container) exitWith { _container };

private _pos = OT_factoryPos findEmptyPosition [5, 100, OT_item_CargoContainer];
if (_pos isEqualTo []) exitWith { objNull };

_container = OT_item_CargoContainer createVehicle _pos;
[_container, (server getVariable ["generals", []]) select 0] call OT_fnc_setOwner;
clearWeaponCargoGlobal _container;
clearMagazineCargoGlobal _container;
clearBackpackCargoGlobal _container;
clearItemCargoGlobal _container;
_container;
