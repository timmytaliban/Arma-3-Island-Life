/*
    File: fn_esmsState.sqf

    Description:
    Details of an Emergency Status (Config_ESMS.hpp), for the HUD, the hover box
    and the panels.

    PARAMETERS:
        0: NUMBER - (Optional) State index; default the current one (life_esms)

    RETURNS:
        ARRAY - [index, name, colour as "#RRGGBB", description]
*/
params [["_state",-1,[0]]];
if (_state < 0) then {_state = (missionNamespace getVariable ["life_esms",[0]]) param [0,0];};

private _cfg = missionConfigFile >> "ESMS";
private _class = (getArray (_cfg >> "states")) param [_state,"normal"];
private _name = getText (_cfg >> _class >> "name");
if (isLocalized _name) then {_name = localize _name;};
private _desc = getText (_cfg >> _class >> "description");
if (isLocalized _desc) then {_desc = localize _desc;};

private _c = getArray (_cfg >> _class >> "colour");
if !(count _c isEqualTo 4) then {_c = [1,1,1,1];};
private _digits = "0123456789ABCDEF";
private _fnc_hex = {
    params ["_v"];
    private _n = round ((_v max 0 min 1) * 255);
    (_digits select [floor (_n / 16),1]) + (_digits select [_n mod 16,1])
};

[_state,_name,format ["#%1%2%3",[_c select 0] call _fnc_hex,[_c select 1] call _fnc_hex,[_c select 2] call _fnc_hex],_desc]
