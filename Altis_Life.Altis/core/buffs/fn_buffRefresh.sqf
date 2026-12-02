/*
    File: fn_buffRefresh.sqf

    Description:
    Works out the combined effect of every active buff (life_buffs) and
    applies it: weapon sway now, stamina in fn_buffLoop.sqf, thirst / hunger
    in fn_survival.sqf (through life_fnc_survivalRates). Also redraws the
    HUD icons. Called whenever a buff starts or ends.

        life_buff_stamina  Added up      (0.1 + 0.2 = +30%)
        life_buff_sway     Multiplied    (0.9 * 0.9 = 0.81)
        life_buff_thirst   Multiplied
        life_buff_hunger   Multiplied
*/
private _stamina = 0;
private _sway = 1;
private _thirst = 1;
private _hunger = 1;
private _limbProtect = false;

{
    private _cfg = missionConfigFile >> "Buffs" >> (_x select 0);
    _stamina = _stamina + getNumber (_cfg >> "stamina");
    _sway = _sway * ((1 + getNumber (_cfg >> "sway")) max 0);
    if (isNumber (_cfg >> "thirst")) then {_thirst = _thirst * ((getNumber (_cfg >> "thirst")) max 0);};
    if (isNumber (_cfg >> "hunger")) then {_hunger = _hunger * ((getNumber (_cfg >> "hunger")) max 0);};
    if ((getNumber (_cfg >> "limbProtect")) isEqualTo 1) then {_limbProtect = true;};
} forEach life_buffs;

life_buff_stamina = _stamina max -0.9; //Never drain more than 10x as fast
life_buff_sway = _sway;
life_buff_thirst = _thirst;
life_buff_hunger = _hunger;
life_buff_limbProtect = _limbProtect; //Arms / legs can't be injured (fn_handleDamage.sqf)

//Weapon sway (the admin No Recoil power keeps it at 0)
player setCustomAimCoef ([life_buff_sway,0] select life_admin_noRecoil);

[] call life_fnc_buffHud;
