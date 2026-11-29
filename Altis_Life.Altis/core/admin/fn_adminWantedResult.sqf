#include "..\..\script_macros.hpp"
/*
    File: fn_adminWantedResult.sqf

    Description:
    Shows "Wanted: Yes ($bounty)" in red or "Wanted: No" in green on the
    admin menu's player info panel (2933). Sent back by
    TON_fnc_adminPlayerWanted on the server.

    PARAMETERS:
        0: OBJECT - The player
        1: BOOL   - Wanted
        2: NUMBER - Bounty
*/
disableSerialization;
params [
    ["_target",objNull,[objNull]],
    ["_wanted",false,[false]],
    ["_bounty",0,[0]]
];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if !(_target isEqualTo life_admin_infoTarget) exitWith {}; //Another player was selected since

private _status = if (_wanted) then {
    format ["<t color='#FF3B3B'>%1 ($%2)</t>",localize "STR_Global_Yes",[_bounty] call life_fnc_numberText]
} else {
    format ["<t color='#3BFF5C'>%1</t>",localize "STR_Global_No"]
};

CONTROL(2900,2933) ctrlSetStructuredText parseText format ["<t size='0.9'><t color='#B5B5B5'>%1</t> %2</t>",localize "STR_Admin_InfoWanted",_status];
