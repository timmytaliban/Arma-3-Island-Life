#include "..\..\script_macros.hpp"
/*
    File: fn_buffTooltips.sqf

    Description:
    While the player menu (Y) is open, hovering the mouse over a buff icon next
    to the HUD shows what it is in a box just above the icons: name, time left
    and each effect, green if it helps, red if it hurts, e.g.
        Cocaine (Processed) (08:12 left)
        +50% Stamina                      (green)
        +10% Weapon Sway                  (red)
        +50% Thirst Consumption Rate      (red)
    Helps: more stamina, less sway, slower thirst / hunger, arm / leg protection.

    The HUD itself can't be hovered, so the player menu has invisible spots over
    the 3 icons (player_inv.hpp, 2040 - 2042; they set life_buff_hover) and the
    box (2043). Same order as the icons (fn_buffHud.sqf). Spawned when the menu
    opens (fn_p_openMenu.sqf); runs until it closes.
    Also the Emergency Status at the bottom right (2044 / 2045, life_buff_hover = 10).
*/
#define HOVER_IDCS [2040,2041,2042]
#define GREEN "#3BFF5C"
#define RED "#FF4D4D"
disableSerialization;

private _display = findDisplay 2001;
if (isNull _display) exitWith {};
private _box = _display displayCtrl 2043;
life_buff_hover = -1;
_box ctrlShow false;

private _fnc_pct = {params ["_n"]; format ["%1%2%3",["","+"] select (_n > 0),round (_n * 100),"%"]};
private _fnc_line = {params ["_good","_text"]; format ["<t color='%1'>%2</t>",[RED,GREEN] select _good,_text]};

while {!isNull _display} do {
    //Spots only where there's a buff
    {(_display displayCtrl _x) ctrlShow (count life_buffs > _forEachIndex);} forEach HOVER_IDCS;

    //Emergency Status (hover spot 2044): its description, and who declared it, why and how long ago
    private _esmsBox = _display displayCtrl 2045;
    if (life_buff_hover isEqualTo 10) then {
        ([] call life_fnc_esmsState) params ["_state","_sName","_hex","_desc"];
        (missionNamespace getVariable ["life_esms",[0,"","",0,""]]) params ["",["_by",""],["_why",""],["_at",0]];
        private _ago = round (((serverTime - _at) max 0) / 60);
        private _lines = [
            format ["<t font='RobotoCondensedBold'>%1 <t color='%2'>%3</t></t>",localize "STR_ESMS_Title",_hex,_sName],
            _desc
        ];
        if (_state > 0) then {
            _lines pushBack format ["<t color='#B5B5B5'>%1</t> %2 (%3)",localize "STR_ESMS_DeclaredBy",_by,format [localize "STR_ESMS_MinAgo",_ago]];
            _lines pushBack format ["<t color='#B5B5B5'>%1</t> %2",localize "STR_ESMS_Reason",_why];
        };
        _esmsBox ctrlSetStructuredText parseText format ["<t size='0.85'>%1</t>",_lines joinString "<br/>"];
        private _pos = ctrlPosition _esmsBox;
        private _h = (ctrlTextHeight _esmsBox) + 0.005;
        _pos set [3,_h];
        _pos set [1,(0.962 * safezoneH + safezoneY) - _h]; //Bottom just above the Emergency Status
        _esmsBox ctrlSetPosition _pos;
        _esmsBox ctrlCommit 0;
        _esmsBox ctrlShow true;
    } else {
        _esmsBox ctrlShow false;
    };

    private _entry = if (life_buff_hover < 0) then {[]} else {life_buffs param [life_buff_hover,[]]};
    if (_entry isEqualTo []) then {
        _box ctrlShow false;
    } else {
        _entry params ["_class","_end"];
        private _cfg = missionConfigFile >> "Buffs" >> _class;
        private _name = getText (_cfg >> "displayName");
        if (isLocalized _name) then {_name = localize _name;};
        if (_name isEqualTo "") then {_name = _class;};

        private _lines = [format ["<t font='RobotoCondensedBold'>%1</t>",format [localize "STR_Buff_TipTitle",_name,[(_end - time) max 0,"MM:SS"] call BIS_fnc_secondsToString]]];
        if ((getNumber (_cfg >> "limbProtect")) isEqualTo 1) then {_lines pushBack ([true,localize "STR_Buff_TipLimbs"] call _fnc_line);};
        private _stamina = getNumber (_cfg >> "stamina");
        if !(_stamina isEqualTo 0) then {_lines pushBack ([_stamina > 0,format [localize "STR_Buff_TipStamina",[_stamina] call _fnc_pct]] call _fnc_line);};
        private _sway = getNumber (_cfg >> "sway");
        if !(_sway isEqualTo 0) then {_lines pushBack ([_sway < 0,format [localize "STR_Buff_TipSway",[_sway] call _fnc_pct]] call _fnc_line);};
        {
            _x params ["_key","_str"];
            if (isNumber (_cfg >> _key)) then {
                private _change = (getNumber (_cfg >> _key)) - 1; //1.25 -> +25%
                if !(_change isEqualTo 0) then {_lines pushBack ([_change < 0,format [localize _str,[_change] call _fnc_pct]] call _fnc_line);};
            };
        } forEach [["hunger","STR_Buff_TipHunger"],["thirst","STR_Buff_TipThirst"]];

        _box ctrlSetStructuredText parseText format ["<t size='0.85'>%1</t>",_lines joinString "<br/>"];
        //Fit the text; bottom just above the icons
        private _pos = ctrlPosition _box;
        private _h = (ctrlTextHeight _box) + 0.005;
        _pos set [3,_h];
        _pos set [1,(0.962 * safezoneH + safezoneY) - _h];
        _box ctrlSetPosition _pos;
        _box ctrlCommit 0;
        _box ctrlShow true;
    };
    uiSleep 0.2;
};
life_buff_hover = -1;
