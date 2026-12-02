#include "..\..\script_macros.hpp"
/*
    File: fn_adminEnvironment.sqf

    Description:
    The admin menu's Weather / Time panel (centre column).
    The actual change is made on the server (TON_fnc_adminSetEnvironment)
    so it affects every player.

    PARAMETERS:
        0: STRING - "toggle"     Open / close the panel (sets the sliders to the current time / fog)
                    "slider"     Time slider moved (1: NUMBER - minutes), update the time label
                    "fogslider"  Fog slider moved (1: NUMBER - 0-100), update the fog label
                    "weather"    Change weather (1: NUMBER - 0 Clear, 1 Overcast, 2 Rain, 3 Thunderstorm)
                    "time"       Set the time to the time slider's value
                    "fog"        Set the fog to the fog slider's value
                    "lightslider" / "windslider"  Lightning / Wind slider moved, update its label
                    "lightning" / "wind"          Set lightning / wind to its slider's value
*/
#define MIN_ADMIN_LEVEL 2

disableSerialization;
params [["_mode","",[""]],["_value",0,[0]]];

private _display = ([] call life_fnc_adminDisplay);
if (isNull _display) exitWith {};
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

//Minutes -> "HH:MM"
private _fnc_format = {
    params ["_minutes"];
    private _h = floor (_minutes / 60);
    private _m = _minutes mod 60;
    format ["%1%2:%3%4",["","0"] select (_h < 10),_h,["","0"] select (_m < 10),_m]
};

switch (_mode) do {
    case "toggle": {
        if (life_admin_envMode) exitWith {["info"] call life_fnc_adminSetPanel;};
        ["env"] call life_fnc_adminSetPanel;

        //Time slider, in minutes
        private _slider = _display displayCtrl 2951;
        private _now = floor (daytime * 60);
        _slider sliderSetRange [0,1439];
        _slider sliderSetSpeed [1,60]; //Arrows: 1 minute, clicking the bar: 1 hour
        _slider sliderSetPosition _now;
        (_display displayCtrl 2952) ctrlSetText ([_now] call _fnc_format);

        //Fog slider, 0 - 100%
        private _fogSlider = _display displayCtrl 2955;
        private _fogNow = round (fog * 100);
        _fogSlider sliderSetRange [0,100];
        _fogSlider sliderSetSpeed [1,10];
        _fogSlider sliderSetPosition _fogNow;
        (_display displayCtrl 2956) ctrlSetText format ["%1%2",_fogNow,"%"];

        //Lightning and Wind sliders, 0 - 100%
        {
            _x params ["_sliderIdc","_valueIdc","_now"];
            private _ctrl = _display displayCtrl _sliderIdc;
            _ctrl sliderSetRange [0,100];
            _ctrl sliderSetSpeed [1,10];
            _ctrl sliderSetPosition _now;
            (_display displayCtrl _valueIdc) ctrlSetText format ["%1%2",_now,"%"];
        } forEach [
            [2968,2969,round (lightnings * 100)],
            [2972,2973,round ((windStr min 1) * 100)]
        ];
    };

    case "lightslider": {
        (_display displayCtrl 2969) ctrlSetText format ["%1%2",round _value,"%"];
    };

    case "windslider": {
        (_display displayCtrl 2973) ctrlSetText format ["%1%2",round _value,"%"];
    };

    case "lightning": {
        private _lightning = (round (sliderPosition (_display displayCtrl 2968))) / 100;
        [player,-1,-1,-1,_lightning,-1] remoteExec ["TON_fnc_adminSetEnvironment",RSERV];
    };

    case "wind": {
        private _wind = (round (sliderPosition (_display displayCtrl 2972))) / 100;
        [player,-1,-1,-1,-1,_wind] remoteExec ["TON_fnc_adminSetEnvironment",RSERV];
    };

    case "slider": {
        (_display displayCtrl 2952) ctrlSetText ([round _value] call _fnc_format);
    };

    case "fogslider": {
        (_display displayCtrl 2956) ctrlSetText format ["%1%2",round _value,"%"];
    };

    case "weather": {
        [player,_value,-1,-1] remoteExec ["TON_fnc_adminSetEnvironment",RSERV];
    };

    case "time": {
        private _minutes = round (sliderPosition (_display displayCtrl 2951));
        [player,-1,_minutes,-1] remoteExec ["TON_fnc_adminSetEnvironment",RSERV];
    };

    case "fog": {
        private _fog = (round (sliderPosition (_display displayCtrl 2955))) / 100;
        [player,-1,-1,_fog] remoteExec ["TON_fnc_adminSetEnvironment",RSERV];
    };
};
