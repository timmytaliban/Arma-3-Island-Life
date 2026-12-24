#include "..\..\script_macros.hpp"
/*
    File: fn_adminGangs.sqf

    Description:
    The Super Admin Menu's Manage Gangs (centre, Server section): every gang
    (name, total members / max, leader, bank) with its members under it
    (leader marked, online ones green). Select a gang or a member, then:
        Force Disband        - the gang of the selected row
        Kick Player          - the selected member (not the leader: promote someone else first)
        Promote to Leader    - the selected member
    Each asks to confirm. Done on the server (TON_fnc_adminGangs, level 5), which
    sends back the updated list (fn_adminGangsData.sqf).

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel
                    "refresh" Ask the server for the gangs
                    "render"  Draw life_sa_gangData
                    "disband" / "kick" / "promote"  (must be spawned: confirm)
*/
#define MIN_ADMIN_LEVEL 4

disableSerialization;
params [["_mode","",[""]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {};
private _display = findDisplay 3100;
if (isNull _display) exitWith {};
private _list = _display displayCtrl 3190;

//Selected row: lbData "g:<gang id>" or "m:<gang id>:<uid>" -> [gang, member uid ("" for a gang row)]
private _fnc_selected = {
    private _sel = lbCurSel _list;
    private _data = if (_sel < 0) then {""} else {_list lbData _sel};
    private _parts = _data splitString ":";
    if (count _parts < 2) exitWith {[[],""]};
    private _gangId = parseNumber (_parts select 1);
    private _gang = life_sa_gangData param [life_sa_gangData findIf {(_x select 0) isEqualTo _gangId},[]];
    [_gang,_parts param [2,""]]
};
private _fnc_confirm = {
    params ["_text","_title"];
    [_text,_title,localize "STR_Global_Yes",localize "STR_Global_No"] call BIS_fnc_guiMessage
};

switch (_mode) do {
    case "toggle": {
        if (life_sa_panel isEqualTo "gangs") exitWith {["info"] call life_fnc_adminMenuPanel;};
        ["gangs"] call life_fnc_adminMenuPanel;
        ["refresh"] call life_fnc_adminGangs;
    };

    case "refresh": {
        lbClear _list;
        _list lbAdd localize "STR_Wanted_Loading";
        [player,"list"] remoteExec ["TON_fnc_adminGangs",RSERV];
    };

    case "render": {
        private _selData = if (lbCurSel _list < 0) then {""} else {_list lbData (lbCurSel _list)};
        lbClear _list;
        private _fnc_row = {
            params ["_text","_colour","_data"];
            private _index = _list lbAdd _text;
            _list lbSetData [_index,_data];
            _list lbSetColor [_index,_colour];
            if (_data isEqualTo _selData && {!(_data isEqualTo "")}) then {_list lbSetCurSel _index;};
        };

        [format ["- %1 (%2) -",localize "STR_SA_ManageGangs",count life_sa_gangData],[0.3843,0.7019,0.8862,1],""] call _fnc_row;
        if (life_sa_gangData isEqualTo []) exitWith {[localize "STR_SA_GangNone",[0.6,0.6,0.6,1],""] call _fnc_row;};
        {
            _x params ["_id","_name","_owner","_members","_max","_bank"];
            private _leader = _members param [_members findIf {(_x select 0) isEqualTo _owner},[_owner,_owner,false]];
            [format ["%1  |  %2 %3 / %4  |  %5 %6  |  %7 $%8",
                _name,localize "STR_SA_GangMembers",count _members,_max,localize "STR_SA_GangLeader",_leader select 1,localize "STR_SA_Bank",[_bank] call life_fnc_numberText],
                [1,0.8,0.3,1],format ["g:%1",_id]] call _fnc_row;

            //Leader first, then the rest A-Z
            private _others = [_members select {!((_x select 0) isEqualTo _owner)},[],{toLower (_x select 1)},"ASCEND"] call BIS_fnc_sortBy;
            private _sorted = (_members select {(_x select 0) isEqualTo _owner}) + _others;
            {
                _x params ["_uid","_mName","_online"];
                private _tags = [];
                if (_uid isEqualTo _owner) then {_tags pushBack localize "STR_SA_GangLeaderTag";};
                _tags pushBack localize (["STR_SA_Offline","STR_SA_GangOnline"] select _online);
                [format ["      %1  (%2)",_mName,_tags joinString ", "],[[0.85,0.85,0.85,1],[0.3,1,0.4,1]] select _online,format ["m:%1:%2",_id,_uid]] call _fnc_row;
            } forEach _sorted;
        } forEach life_sa_gangData;
    };

    case "disband": {
        (call _fnc_selected) params ["_gang"];
        if (_gang isEqualTo []) exitWith {hint localize "STR_SA_GangSelect";};
        _gang params ["_id","_name","","_members"];
        if !([format [localize "STR_SA_GangDisbandConfirm",_name,count _members],localize "STR_SA_GangDisband"] call _fnc_confirm) exitWith {hint localize "STR_NOTF_ActionCancel";};
        [player,"disband",_id] remoteExec ["TON_fnc_adminGangs",RSERV];
    };

    case "kick";
    case "promote": {
        (call _fnc_selected) params ["_gang","_uid"];
        if (_gang isEqualTo [] || {_uid isEqualTo ""}) exitWith {hint localize "STR_SA_GangSelectMember";};
        _gang params ["_id","_name","_owner","_members"];
        if (_uid isEqualTo _owner) exitWith {hint localize (["STR_SA_GangKickLeader","STR_SA_GangAlreadyLeader"] select (_mode isEqualTo "promote"));};
        private _mName = (_members param [_members findIf {(_x select 0) isEqualTo _uid},[_uid,_uid]]) select 1;
        private _kick = _mode isEqualTo "kick";
        if !([format [localize (["STR_SA_GangPromoteConfirm","STR_SA_GangKickConfirm"] select _kick),_mName,_name],localize (["STR_SA_GangPromote","STR_SA_GangKick"] select _kick)] call _fnc_confirm) exitWith {hint localize "STR_NOTF_ActionCancel";};
        [player,_mode,_id,_uid] remoteExec ["TON_fnc_adminGangs",RSERV];
    };
};
