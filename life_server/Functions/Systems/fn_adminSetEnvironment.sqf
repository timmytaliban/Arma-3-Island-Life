#include "\life_server\script_macros.hpp"
/*
    File: fn_adminSetEnvironment.sqf

    Description:
    Changes the weather and/or time of day for every player. Weather and
    date set on the server are synced to all clients (and to players who
    join later). Called from the admin menu's Weather / Time dialog.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: NUMBER - Weather: 0 Clear, 1 Overcast, 2 Rain, 3 Thunderstorm, -1 = no change
        2: NUMBER - Time of day in minutes (0 - 1439), -1 = no change
        3: NUMBER - Fog density (0 - 1), -1 = no change
        4: NUMBER - Lightning (0 - 1), -1 = no change
        5: NUMBER - Wind strength (0 - 1), -1 = no change
*/
#define MIN_ADMIN_LEVEL 2

params [
    ["_unit",objNull,[objNull]],
    ["_weather",-1,[0]],
    ["_minutes",-1,[0]],
    ["_fog",-1,[0]],
    ["_lightning",-1,[0]],
    ["_wind",-1,[0]]
];

if !([_unit,MIN_ADMIN_LEVEL,"TON_fnc_adminSetEnvironment"] call TON_fnc_adminCheckLevel) exitWith {};

private _adminName = _unit getVariable ["realname",name _unit];

if (_weather in [0,1,2,3]) then {
    //[overcast, rain, lightnings, fog, gusts]
    //Overcast stays below ~0.7 so the engine doesn't start its own rain
    (switch (_weather) do {
        case 0: {[0,    0,   0, 0,    0]};
        case 1: {[0.65, 0,   0, 0.05, 0.2]};
        case 2: {[0.85, 0.7, 0, 0.1,  0.4]};
        case 3: {[1,    1,   1, 0.1,  1]};
    }) params ["_overcast","_rain","_lightnings","_fog","_gusts"];

    0 setOvercast _overcast;
    0 setLightnings _lightnings;
    0 setFog _fog;
    0 setGusts _gusts;
    forceWeatherChange;
    0 setRain _rain; //After forceWeatherChange so it applies straight away

    //One message per weather so each client shows it in their own language
    private _msg = ["STR_ANOTF_Weather_Clear","STR_ANOTF_Weather_Overcast","STR_ANOTF_Weather_Rain","STR_ANOTF_Weather_Storm"] select _weather;
    [4,_msg,true,[_adminName]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
};

if (_minutes >= 0 && {_minutes < 1440}) then {
    private _hour = floor (_minutes / 60);
    private _minute = _minutes mod 60;
    date params ["_year","_month","_day"];
    setDate [_year,_month,_day,_hour,_minute];

    private _time = format ["%1:%2",[str _hour,"0" + str _hour] select (_hour < 10),[str _minute,"0" + str _minute] select (_minute < 10)];
    [4,"STR_ANOTF_TimeChanged",true,[_adminName,_time]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
};

if (_fog >= 0 && {_fog <= 1}) then {
    0 setFog _fog;
    [4,"STR_ANOTF_FogChanged",true,[_adminName,format ["%1%2",round (_fog * 100),"%"]]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
};

if (_lightning >= 0 && {_lightning <= 1}) then {
    0 setLightnings _lightning;
    [4,"STR_ANOTF_LightningChanged",true,[_adminName,format ["%1%2",round (_lightning * 100),"%"]]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
};

if (_wind >= 0 && {_wind <= 1}) then {
    0 setWindStr _wind;
    0 setWindForce _wind;
    0 setGusts _wind;
    [4,"STR_ANOTF_WindChanged",true,[_adminName,format ["%1%2",round (_wind * 100),"%"]]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
};

//Server RPT log: what changed
private _changes = [];
if (_weather in [0,1,2,3]) then {_changes pushBack format ["Weather %1",["Clear","Overcast","Rain","Thunderstorm"] select _weather];};
if (_minutes >= 0 && {_minutes < 1440}) then {_changes pushBack format ["Time %1:%2",floor (_minutes / 60),[str (_minutes mod 60),"0" + str (_minutes mod 60)] select ((_minutes mod 60) < 10)];};
if (_fog >= 0 && {_fog <= 1}) then {_changes pushBack format ["Fog %1%2",round (_fog * 100),"%"];};
if (_lightning >= 0 && {_lightning <= 1}) then {_changes pushBack format ["Lightning %1%2",round (_lightning * 100),"%"];};
if (_wind >= 0 && {_wind <= 1}) then {_changes pushBack format ["Wind %1%2",round (_wind * 100),"%"];};
if !(_changes isEqualTo []) then {[_unit,"Weather / Time",objNull,_changes joinString ", "] call TON_fnc_adminLogWrite;};
