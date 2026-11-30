/*
    File: fn_survivalRates.sqf

    Description:
    Returns how fast THIS player is getting thirsty / hungry compared to
    normal: every active modifier from life_fnc_survivalModifier multiplied
    together (no modifiers = [1,1]). Used by fn_survival.sqf; also handy for
    showing an item's effect.

    RETURNS:
        ARRAY - [thirst multiplier, hunger multiplier]
*/
private _thirst = life_buff_thirst; //Buffs (Config_Buffs.hpp thirst / hunger), see life_fnc_buffRefresh
private _hunger = life_buff_hunger;
{
    _thirst = _thirst * (_x select 1);
    _hunger = _hunger * (_x select 2);
} forEach life_survival_mods;

[_thirst,_hunger]
