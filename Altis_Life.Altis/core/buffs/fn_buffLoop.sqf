/*
    File: fn_buffLoop.sqf

    Description:
    Runs while THIS player has at least one buff (started by
    life_fnc_buffApply, stops by itself when none are left):
      - Stamina: when stamina goes down, gives part of it back, so +10%
        stamina = it drains 1.1x slower (a negative bonus drains it faster).
        Nothing happens if stamina is off (enable_fatigue / admin No Stamina).
      - Ends buffs that have run out ("... has worn off" above the HUD).
      - Ends every buff on death.
      - Makes HUD icons blink in their last 30 seconds.
*/
private _last = getStamina player;
private _unit = player;
private _nextHud = 0;

for "_i" from 0 to 1 step 0 do {
    //Death: every buff ends
    if (!alive player) exitWith {
        life_buffs = [];
        [] call life_fnc_buffRefresh;
    };
    if (life_buffs isEqualTo []) exitWith {[] call life_fnc_buffRefresh;};

    //Wearing off
    private _ended = life_buffs select {time >= (_x select 1)};
    if !(_ended isEqualTo []) then {
        life_buffs = life_buffs - _ended;
        [] call life_fnc_buffRefresh;
        {
            private _name = getText (missionConfigFile >> "Buffs" >> (_x select 0) >> "displayName");
            if (isLocalized _name) then {_name = localize _name;};
            [format [localize "STR_Buff_WoreOff",_name],[0.85,0.85,0.85,1]] call life_fnc_hudMessage;
        } forEach _ended;
    };

    //Stamina
    if !(player isEqualTo _unit) then {_unit = player; _last = getStamina player;}; //New body
    private _now = getStamina player;
    if (!(life_buff_stamina isEqualTo 0) && {isStaminaEnabled player} && {!life_admin_noStamina} && {_now < _last}) then {
        //Give back (or take extra) so the drain is 1 / (1 + bonus) of normal
        _now = (_now + ((_last - _now) * (life_buff_stamina / (1 + life_buff_stamina)))) max 0;
        player setStamina _now;
    };
    _last = _now;

    //Blinking icons
    if (diag_tickTime >= _nextHud) then {
        _nextHud = diag_tickTime + 0.5;
        [] call life_fnc_buffHud;
    };

    uiSleep 0.2;
};
