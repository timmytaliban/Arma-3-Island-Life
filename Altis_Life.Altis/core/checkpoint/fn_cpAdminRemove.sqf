#include "..\..\script_macros.hpp"
/*
    File: fn_cpAdminRemove.sqf

    Description:
    Admin command "Remove Checkpoints" (admin menu and Super Admin Menu).
    Opens the map with every checkpoint item marked; clicking on the map
    removes all of them within adminRemoveRadius (100 m) of the click
    (TON_fnc_checkpointRemove "area"). Closing the map without clicking cancels.
    Settings: config\Config_Checkpoints.hpp (adminLevel, adminRemoveRadius).

    PARAMETERS:
        0: STRING - "open", or "click" (from the map; 1: ARRAY - position)
*/
params [["_mode","open",[""]],["_pos",[],[[]]]];
private _cfg = missionConfigFile >> "Checkpoints";
if (FETCH_CONST(life_adminlevel) < getNumber (_cfg >> "adminLevel")) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

//Map markers for every item (local, removed afterwards)
private _fnc_clearMarkers = {
    {deleteMarkerLocal _x;} forEach (missionNamespace getVariable ["life_cp_adminMarkers",[]]);
    life_cp_adminMarkers = [];
};

switch (_mode) do {
    case "open": {
        closeDialog 0;
        call _fnc_clearMarkers;
        {
            if !(isNull _x) then {
                private _m = createMarkerLocal [format ["life_cp_admin_%1",_forEachIndex],getPosATL _x];
                _m setMarkerTypeLocal "mil_dot";
                _m setMarkerColorLocal "ColorOrange";
                _m setMarkerSizeLocal [0.6,0.6];
                (_x getVariable ["life_cp",["","",""]]) params ["","_by"];
                _m setMarkerTextLocal _by;
                life_cp_adminMarkers pushBack _m;
            };
        } forEach (missionNamespace getVariable ["life_cp_objects",[]]);

        life_cp_adminPending = true;
        openMap [true,false];
        onMapSingleClick "[""click"",_pos] call life_fnc_cpAdminRemove; true";
        hint format [localize "STR_CP_AdminSelect",getNumber (_cfg >> "adminRemoveRadius")];

        //Cancelled if the map is closed first; markers go either way
        [_fnc_clearMarkers] spawn {
            params ["_fnc_clearMarkers"];
            private _timeout = diag_tickTime + 5;
            waitUntil {visibleMap || {diag_tickTime > _timeout}};
            waitUntil {!visibleMap};
            call _fnc_clearMarkers;
            if (life_cp_adminPending) then {
                life_cp_adminPending = false;
                onMapSingleClick "";
                hint localize "STR_CP_AdminCancelled";
            };
        };
    };

    case "click": {
        if (!(missionNamespace getVariable ["life_cp_adminPending",false]) || {count _pos < 2}) exitWith {};
        life_cp_adminPending = false;
        onMapSingleClick "";
        openMap [false,false];
        [player,"area",_pos] remoteExec ["TON_fnc_checkpointRemove",RSERV];
    };
};
