/*
    Description:
    What a dealer pays for a vehicle. Even with every discount, buying or building a vehicle costs more
    than this, so it can't be turned into profit. Stolen vehicles are worth far less.

    Parameters:
        _this: OBJECT - The vehicle

    Usage: _price = _vehicle call OT_fnc_getVehicleSellPrice;

    Returns: NUMBER - Price in dollars
*/

private _vehicle = _this;
private _basePrice = (cost getVariable [typeOf _vehicle, [0, 0, 0, 0]]) select 0;
private _rate = [0.35, 0.1] select (_vehicle getVariable ["stolen", false]);

private _parts = (getAllHitPointsDamage _vehicle) param [2, []];
private _wear = 0;
if (_parts isNotEqualTo []) then {
    { _wear = _wear + _x } forEach _parts;
    _wear = _wear / (count _parts);
};

round (_basePrice * _rate * (1 - (damage _vehicle)) * (1 - _wear));
