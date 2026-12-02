/*
    File: fn_adminTarget.sqf

    Description:
    The player an admin command acts on:
      - Super Admin Menu open: the player selected there (life_sa_selected),
        if they're online (objNull if offline or nobody is selected)
      - Otherwise: the player selected in the admin menu's player list (2902)

    RETURNS:
        OBJECT - The player, or objNull
*/
if !(isNull (findDisplay 3100)) exitWith {
    if (life_sa_selected isEqualTo "") exitWith {objNull};
    allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo life_sa_selected},objNull]
};

private _data = lbData [2902,lbCurSel 2902];
if (_data isEqualTo "") exitWith {objNull};
private _unit = call compile format ["%1",_data];
if (isNil "_unit" || {!(_unit isEqualType objNull)}) then {objNull} else {_unit}
