/*
    File: fn_policeDbList.sqf

    Description:
    Receives the online wanted players for the Police Menu's Database
    ([[uid, name], ...]) from TON_fnc_policeDatabase, and redraws the list.

    PARAMETERS:
        0: ARRAY - [[uid, name], ...]
*/
params [["_list",[],[[]]]];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (!life_police_dbMode || {isNull (findDisplay 9950)}) exitWith {};

life_police_dbWanted = _list;
["fill"] call life_fnc_policeDatabase;
