/*
    File: fn_adminDisplay.sqf

    Description:
    The menu the admin panels are in right now: the Super Admin Menu (3100)
    if it's open, otherwise the admin menu (2900). Used by the admin panels
    the Super Admin Menu also has (ESP, Comp, Weather / Time, Admin Logs, Jail).

    RETURNS:
        DISPLAY - displayNull if neither is open
*/
private _sa = findDisplay 3100;
if (isNull _sa) then {findDisplay 2900} else {_sa}
