#include "..\..\script_macros.hpp"
/*
    File: fn_policeRevoke.sqf

    Description:
    The Police Menu's Revoke License command. Pick an online civilian on the
    right; their civilian licenses show in the centre with tick boxes. Double-click to tick
    the ones to revoke, type a Justification, and press Revoke License. A
    Yes / No popup asks to confirm; only Yes revokes them.

    Licenses live on the civilian's own machine, so requests go through the
    server (TON_fnc_policeRevoke, cops only). Their game revokes and saves
    them (fn_policeRevokeClient.sqf) and sends back the licenses they still
    hold (fn_policeRevokeList.sqf). Everyone is told in chat.

    PARAMETERS:
        0: STRING - "toggle" Open / close the panel
                    "select" A player was selected: load their licenses
                    "tick"   A license row was double-clicked: tick / untick it
                    "revoke" Confirm, then revoke the ticked licenses (must be spawned)
*/
#define TICK_ON "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_checked_ca.paa"
#define TICK_OFF "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_unchecked_ca.paa"

disableSerialization;
params [["_mode","",[""]]];

if !(playerSide isEqualTo west) exitWith {};
private _display = findDisplay 9950;
if (isNull _display) exitWith {};
private _players = _display displayCtrl 9970;
private _licenses = _display displayCtrl 9971;

switch (_mode) do {
    case "toggle": {
        if (life_police_rvMode) exitWith {["overview"] call life_fnc_policePlaceholder;}; //Back to the Overview
        ["revoke"] call life_fnc_policeSetPanel;

        life_police_rvTarget = objNull;
        life_police_rvChecked = [];
        lbClear _licenses;
        _licenses lbAdd localize "STR_ANOTF_SelectPlayer";
        (_display displayCtrl 9972) ctrlSetText "";

        //Online civilians
        lbClear _players;
        {
            private _index = _players lbAdd (_x getVariable ["realname",name _x]);
            _players lbSetData [_index,netId _x];
        } forEach (playableUnits select {isPlayer _x}); //TEMP TESTING: everyone. Normal: (playableUnits select {isPlayer _x && {side _x isEqualTo civilian}})
        if (lbSize _players isEqualTo 0) then {_players lbAdd localize "STR_Wanted_NoPlayers";};
    };

    case "select": {
        private _netId = _players lbData (lbCurSel _players);
        private _target = if (_netId isEqualTo "") then {objNull} else {objectFromNetId _netId};
        if (isNull _target) exitWith {};

        life_police_rvTarget = _target;
        life_police_rvChecked = [];
        lbClear _licenses;
        _licenses lbAdd localize "STR_Wanted_Loading";
        [player,_target,"query"] remoteExec ["TON_fnc_policeRevoke",RSERV];
    };

    case "tick": {
        //Double-clicking a row ticks / unticks it (single clicks just highlight)
        private _index = lbCurSel _licenses;
        if (_index < 0) exitWith {};
        private _class = _licenses lbData _index;
        if (_class isEqualTo "") exitWith {};

        if (_class in life_police_rvChecked) then {
            life_police_rvChecked deleteAt (life_police_rvChecked find _class);
            _licenses lbSetPicture [_index,TICK_OFF];
        } else {
            life_police_rvChecked pushBack _class;
            _licenses lbSetPicture [_index,TICK_ON];
        };
    };

    case "revoke": {
        private _target = life_police_rvTarget;
        if (isNull _target) exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        if (life_police_rvChecked isEqualTo []) exitWith {hint localize "STR_Police_RvNoneTicked";};

        private _justification = ctrlText (_display displayCtrl 9972);
        while {(_justification select [0,1]) isEqualTo " "} do {_justification = _justification select [1];};
        if (_justification isEqualTo "") exitWith {hint localize "STR_Police_RvNoJustification";};

        //"Driver License, Pilot License"
        private _names = (life_police_rvChecked apply {
            private _name = M_CONFIG(getText,"Licenses",_x,"displayName");
            [_name,localize _name] select (isLocalized _name)
        }) joinString ", ";
        private _targetName = _target getVariable ["realname",name _target];

        private _yes = [
            format [localize "STR_Police_RvConfirm",_names,_targetName,_justification],
            localize "STR_Police_RvButton",
            localize "STR_Global_Yes",
            localize "STR_Global_No"
        ] call BIS_fnc_guiMessage;
        if !(_yes) exitWith {hint localize "STR_NOTF_ActionCancel";};
        if (isNull _target) exitWith {hint localize "STR_ANOTF_SelectPlayer";}; //Left while the popup was open

        [player,_target,"revoke",+life_police_rvChecked,_justification] remoteExec ["TON_fnc_policeRevoke",RSERV];
        life_police_rvChecked = [];
        if (!isNull _display) then {(_display displayCtrl 9972) ctrlSetText "";};
    };
};
