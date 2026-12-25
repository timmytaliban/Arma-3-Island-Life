#include "..\..\script_macros.hpp"
/*
    File: fn_evidenceResult.sqf

    Description:
    The server's answer to an Evidence Bag seizure (TON_fnc_evidenceSeize). If it
    worked, pays the reward for illegal virtual items, uses up the bag
    (Config_Evidence.hpp useBag) and lists what's left; the menu closes when that
    was the last bag.

    PARAMETERS:
        0: BOOL   - Seized?
        1: STRING - Stringtable key to show
        2: NUMBER - How many items were seized
        3: NUMBER - Reward
        4: NUMBER - Cash seized
*/
params [["_ok",false,[false]],["_key","",[""]],["_count",0,[0]],["_reward",0,[0]],["_cash",0,[0]]];
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo 2)}) exitWith {}; //Only from the server
life_evi_pending = -10;
private _lines = [];
if (!_ok || {_count > 0}) then {_lines pushBack (format [localize _key,_count,[_reward] call life_fnc_numberText]);};
if (_cash > 0) then {_lines pushBack (format [localize "STR_Evi_SeizedCash",[_cash] call life_fnc_numberText]);};
hint (_lines joinString (toString [10]));
if (_ok && {_reward > 0}) then {
    BANK = BANK + _reward;
    [1] call SOCK_fnc_updatePartial;
};
if (_ok && {(getNumber (missionConfigFile >> "Evidence" >> "useBag")) isEqualTo 1}) then {
    [false,"evidencebag",1] call life_fnc_handleInv;
    [] call life_fnc_hudUpdate;
};
if (isNull (findDisplay 3900)) exitWith {};
if ((missionNamespace getVariable ["life_inv_evidenceBag",0]) < 1) exitWith {(findDisplay 3900) closeDisplay 2;};
//Give the changed storage / removed objects a moment to arrive
[] spawn {
    uiSleep 0.3;
    ["draw"] call life_fnc_evidenceMenu;
};
