#include "..\..\script_macros.hpp"
/*
    File: fn_adminEnvironment.sqf

    Description:
    Handles the admin Weather / Time dialog (admin_environment.hpp).
    The actual change is made on the server (TON_fnc_adminSetEnvironment)
    so it affects every player.

    PARAMETERS:
        0: STRING - "init"       Set up the sliders at the current time / fog
                    "slider"     Time slider moved (1: NUMBER - minutes), update the time label
                    "fogslider"  Fog slider moved (1: NUMBER - 0-100), update the fog label
                    "weather"    Change weather (1: NUMBER - 0 Clear, 1 Overcast, 2 Rain, 3 Thunderstorm)
                    "time"       Set the time to the time slider's value
                    "fog"        Set the fog to the fog slider's value
*/
#define MIN_ADMIN_LEVEL 4

disableSerialization;
params [["_mode","",[""]],["_value",0,[0]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

//Minutes -> "HH:MM"
private _fnc_format = {
    params ["_minutes"];
    private _h = floor (_minutes / 60);
    private _m = _minutes mod 60;
    format ["%1%2:%3%4",["","0"] select (_h < 10),_h,["","0"] select (_m < 10),_m]
};

switch (_mode) do {
    case "init": {
        waitUntil {!isNull (findDisplay 9930)};

        //Time slider, in minutes
        private _slider = CONTROL(9930,9931);
        private _now = floor (daytime * 60);
        _slider sliderSetRange [0,1439];
        _slider sliderSetSpeed [1,60]; //Arrows: 1 minute, clicking the bar: 1 hour
        _slider sliderSetPosition _now;
        CONTROL(9930,9932) ctrlSetText ([_now] call _fnc_format);

        //Fog slider, 0 - 100%
        private _fogSlider = CONTROL(9930,9933);
        private _fogNow = round (fog * 100);
        _fogSlider sliderSetRange [0,100];
        _fogSlider sliderSetSpeed [1,10];
        _fogSlider sliderSetPosition _fogNow;
        CONTROL(9930,9934) ctrlSetText format ["%1%2",_fogNow,"%"];
    };

    case "slider": {
        CONTROL(9930,9932) ctrlSetText ([round _value] call _fnc_format);
    };

    case "fogslider": {
        CONTROL(9930,9934) ctrlSetText format ["%1%2",round _value,"%"];
    };

    case "weather": {
        [player,_value,-1,-1] remoteExec ["TON_fnc_adminSetEnvironment",RSERV];
    };

    case "time": {
        private _minutes = round (sliderPosition CONTROL(9930,9931));
        [player,-1,_minutes,-1] remoteExec ["TON_fnc_adminSetEnvironment",RSERV];
    };

    case "fog": {
        private _fog = (round (sliderPosition CONTROL(9930,9933))) / 100;
        [player,-1,-1,_fog] remoteExec ["TON_fnc_adminSetEnvironment",RSERV];
    };
};
