/*
    File: fn_adminStatus.sqf

    Description:
    The Super Admin Menu's status line (3170) above the side-based panels
    (License Menu, Manage Virtual Items, Manage Vehicles, Virtual Item Spawner),
    so it's clear which side is being edited and whether it's live:

        LIVE: You are editing BLUFOR
            The player is online and playing that side: changes happen in their game now.
            "LIVE" green, side in its colour.
        OFFLINE: You are editing Civilian. Make sure this is the correct side you want to edit.
            Offline, or playing another side: changes are saved for next time they play it.
            "OFFLINE" red, side in its colour, the rest orange.

    Side colours match the circle by the dropdown: BLUFOR blue, INDEP green, Civilian purple.
    Called when the panel opens, the side changes or another player is selected.
*/
disableSerialization;

private _display = findDisplay 3100;
if (isNull _display) exitWith {};
private _ctrl = _display displayCtrl 3170;

if (life_sa_selected isEqualTo "") exitWith {
    _ctrl ctrlSetStructuredText parseText format ["<t size='0.85' color='#9A9A9A'>%1</t>",localize "STR_ANOTF_SelectPlayer"];
};

private _sideName = localize (switch (life_sa_side) do {case "cop": {"STR_Admin_LicenseSideCop"}; case "med": {"STR_Admin_LicenseSideMed"}; default {"STR_Admin_LicenseSideCiv"};});
private _sideColour = switch (life_sa_side) do {case "cop": {"#3380FF"}; case "med": {"#33D94D"}; default {"#B34DE6"};};

//Online and playing the side picked?
private _unit = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo life_sa_selected},objNull];
private _playing = if (isNull _unit) then {""} else {switch (side _unit) do {case west: {"cop"}; case independent: {"med"}; default {"civ"};}};

private _text = if (_playing isEqualTo life_sa_side) then {
    format ["<t color='#3BFF5C' font='RobotoCondensedBold'>%1</t> %2 <t color='%3'>%4</t>",
        localize "STR_SA_StatusLive",localize "STR_SA_StatusEditing",_sideColour,_sideName]
} else {
    format ["<t color='#FF3B3B' font='RobotoCondensedBold'>%1</t> <t color='#FFB347'>%2</t> <t color='%3'>%4</t><t color='#FFB347'>. %5</t>",
        localize "STR_SA_StatusOffline",localize "STR_SA_StatusEditing",_sideColour,_sideName,localize "STR_SA_StatusCheck"]
};
_ctrl ctrlSetStructuredText parseText format ["<t size='0.85'>%1</t>",_text];
