#include "..\..\script_macros.hpp"
/*
    File: fn_esmsPanel.sqf

    Description:
    The "Emergency Status" panel, in the Police Menu, the admin menu and the
    Super Admin Menu (same panel, same rules):
        - The current state (its colour), who declared it, why, and how long ago
        - A dropdown of the states that can be declared, a justification, Declare
        - End Emergency Status: only shown once the state has lasted ESMS
          minDuration (15 minutes); until then a countdown shows when it will be
        - Declaring while one is active changes it (and restarts the 15 minutes)
    Done on the server (TON_fnc_esmsSet), which checks the rank / admin level
    and the 15 minutes again. Settings: config\Config_ESMS.hpp.

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel (1: "police" or "admin")
                    "refresh" Update it (state, countdown, End button)
                    "declare" / "end" (must be spawned: confirm)
                    "forcedeclare" / "forcereset" (admins only, spawned):
                        set the picked state now, justification optional /
                        back to Normal now, without waiting the 15 minutes
        1: STRING - "police" or "admin" (for "toggle")
*/
#define ADMIN_LEVEL 1

disableSerialization;
params [["_mode","",[""]],["_source","",[""]]];

//Which menu it's in: the Police Menu, or the admin / Super Admin Menu
private _police = !isNull (findDisplay 9950);
private _display = if (_police) then {findDisplay 9950} else {[] call life_fnc_adminDisplay};
if (isNull _display) exitWith {};
//[info, dropdown, justification label, justification, Declare, End]
private _ids = [[3022,3023,3024,3025,3026,3027],[9985,9986,9987,9988,9989,9990]] select _police;
_ids params ["_idInfo","_idCombo","","_idReason","_idDeclare","_idEnd"];

private _cfg = missionConfigFile >> "ESMS";
private _minTime = getNumber (_cfg >> "minDuration");
private _allowed = if (_police) then {FETCH_CONST(life_coplevel) >= getNumber (_cfg >> "copLevel")} else {FETCH_CONST(life_adminlevel) >= ADMIN_LEVEL};
if (!_allowed) exitWith {hint localize "STR_ANOTF_ErrorLevel";};
private _fnc_clean = {params ["_t"]; toString ((toArray _t) - [60,62,38])};

switch (_mode) do {
    case "toggle": {
        if (_police) then {
            if (life_police_esmsMode) exitWith {["overview"] call life_fnc_policePlaceholder;};
            ["esms"] call life_fnc_policeSetPanel;
        } else {
            if (life_admin_esmsMode) exitWith {["info"] call life_fnc_adminSetPanel;};
            ["esms"] call life_fnc_adminSetPanel;
        };
        if !([life_admin_esmsMode,life_police_esmsMode] select _police) exitWith {life_esms_panelOpen = false;};

        //States that can be declared (not the first, normal one)
        private _combo = _display displayCtrl _idCombo;
        lbClear _combo;
        private _states = getArray (_cfg >> "states");
        for "_i" from 1 to ((count _states) - 1) do {
            ([_i] call life_fnc_esmsState) params ["","_name","_hex"];
            private _index = _combo lbAdd _name;
            _combo lbSetValue [_index,_i];
            _combo lbSetColor [_index,(getArray (_cfg >> (_states select _i) >> "colour"))];
        };
        _combo lbSetCurSel 0;
        (_display displayCtrl _idReason) ctrlSetText "";

        //Keep the countdown / End button up to date while it's open
        life_esms_panelOpen = true;
        ["refresh"] call life_fnc_esmsPanel;
        [_display] spawn {
            params ["_display"];
            waitUntil {
                uiSleep 1;
                if (life_esms_panelOpen && {!isNull _display}) then {["refresh"] call life_fnc_esmsPanel;};
                !life_esms_panelOpen || {isNull _display} || {!(life_admin_esmsMode || life_police_esmsMode)}
            };
            life_esms_panelOpen = false;
        };
    };

    case "refresh": {
        ([] call life_fnc_esmsState) params ["_state","_name","_hex","_desc"];
        (missionNamespace getVariable ["life_esms",[0,"","",0,""]]) params ["",["_by",""],["_why",""],["_at",0]];
        private _elapsed = (serverTime - _at) max 0;
        private _text = format ["<t size='1.15'>%1 <t color='%2' font='RobotoCondensedBold'>%3</t></t><br/><t color='#9A9A9A' size='0.85'>%4</t><br/>",
            localize "STR_ESMS_Title",_hex,_name,_desc];
        if (_state > 0) then {
            _text = _text + format ["<br/><t color='#B5B5B5'>%1</t> %2 (%3)<br/><t color='#B5B5B5'>%4</t> %5<br/>",
                localize "STR_ESMS_DeclaredBy",[_by] call _fnc_clean,format [localize "STR_ESMS_MinAgo",round (_elapsed / 60)],
                localize "STR_ESMS_Reason",[_why] call _fnc_clean];
            if (_elapsed < _minTime) then {
                _text = _text + format ["<t color='#FFB347'>%1</t>",format [localize "STR_ESMS_EndIn",[_minTime - _elapsed,"MM:SS"] call BIS_fnc_secondsToString]];
            } else {
                _text = _text + format ["<t color='#3BFF5C'>%1</t>",localize "STR_ESMS_CanEnd"];
            };
        };
        //Police: when each state should be declared, first (STR_ESMS_PoliceGuide*)
        if (_police) then {
            _text = format ["<t color='#D0D0D0'>%1</t><br/><t color='%2' font='RobotoCondensedBold'>%3</t> = %4<br/><t color='%5' font='RobotoCondensedBold'>%6</t> = %7<br/><t color='%8' font='RobotoCondensedBold'>%9</t> = %10<br/><br/>",
                localize "STR_ESMS_PoliceGuide",
                ([1] call life_fnc_esmsState) select 2,([1] call life_fnc_esmsState) select 1,localize "STR_ESMS_PoliceGuide_Minor",
                ([2] call life_fnc_esmsState) select 2,([2] call life_fnc_esmsState) select 1,localize "STR_ESMS_PoliceGuide_Major",
                ([3] call life_fnc_esmsState) select 2,([3] call life_fnc_esmsState) select 1,localize "STR_ESMS_PoliceGuide_Martial"] + _text;
        };
        (_display displayCtrl _idInfo) ctrlSetStructuredText parseText format ["<t size='0.9'>%1</t>",_text];
        //End: only once it's lasted minDuration
        (_display displayCtrl _idEnd) ctrlShow (_state > 0 && {_elapsed >= _minTime});
        //Admins: Force Reset whenever a state is active (Force Declare is always shown)
        if (!_police) then {(_display displayCtrl 3030) ctrlShow (_state > 0);};
    };

    case "declare": {
        private _combo = _display displayCtrl _idCombo;
        if (lbCurSel _combo < 0) exitWith {hint localize "STR_ESMS_PickState";};
        private _state = _combo lbValue (lbCurSel _combo);
        private _reason = ctrlText (_display displayCtrl _idReason);
        while {(_reason select [0,1]) isEqualTo " "} do {_reason = _reason select [1];};
        if (_reason isEqualTo "") exitWith {hint localize "STR_ESMS_NoReason";};

        ([_state] call life_fnc_esmsState) params ["","_name"];
        private _yes = [format [localize "STR_ESMS_DeclareConfirm",_name,_reason],localize "STR_ESMS_Declare",localize "STR_Global_Yes",localize "STR_Global_No"] call BIS_fnc_guiMessage;
        if (!_yes) exitWith {hint localize "STR_NOTF_ActionCancel";};
        [player,"declare",_state,_reason,["admin","police"] select _police] remoteExec ["TON_fnc_esmsSet",RSERV];
        if !(isNull _display) then {(_display displayCtrl _idReason) ctrlSetText "";};
    };

    case "end": {
        ([] call life_fnc_esmsState) params ["_state","_name"];
        if (_state isEqualTo 0) exitWith {};
        private _yes = [format [localize "STR_ESMS_EndConfirm",_name],localize "STR_ESMS_End",localize "STR_Global_Yes",localize "STR_Global_No"] call BIS_fnc_guiMessage;
        if (!_yes) exitWith {hint localize "STR_NOTF_ActionCancel";};
        [player,"end",0,"",["admin","police"] select _police] remoteExec ["TON_fnc_esmsSet",RSERV];
    };

    case "forcedeclare": {
        if (_police) exitWith {};
        private _combo = _display displayCtrl _idCombo;
        if (lbCurSel _combo < 0) exitWith {hint localize "STR_ESMS_PickState";};
        private _state = _combo lbValue (lbCurSel _combo);
        private _reason = ctrlText (_display displayCtrl _idReason);
        while {(_reason select [0,1]) isEqualTo " "} do {_reason = _reason select [1];};
        if (_reason isEqualTo "") then {_reason = localize "STR_ESMS_ForcedReason";};

        ([_state] call life_fnc_esmsState) params ["","_name"];
        private _yes = [format [localize "STR_ESMS_ForceDeclareConfirm",_name,_reason],localize "STR_ESMS_ForceDeclare",localize "STR_Global_Yes",localize "STR_Global_No"] call BIS_fnc_guiMessage;
        if (!_yes) exitWith {hint localize "STR_NOTF_ActionCancel";};
        [player,"forcedeclare",_state,_reason,"admin"] remoteExec ["TON_fnc_esmsSet",RSERV];
        if !(isNull _display) then {(_display displayCtrl _idReason) ctrlSetText "";};
    };

    case "forcereset": {
        if (_police) exitWith {};
        ([] call life_fnc_esmsState) params ["_state","_name"];
        if (_state isEqualTo 0) exitWith {};
        private _yes = [format [localize "STR_ESMS_ForceResetConfirm",_name],localize "STR_ESMS_ForceReset",localize "STR_Global_Yes",localize "STR_Global_No"] call BIS_fnc_guiMessage;
        if (!_yes) exitWith {hint localize "STR_NOTF_ActionCancel";};
        [player,"forcereset",0,"","admin"] remoteExec ["TON_fnc_esmsSet",RSERV];
    };
};
