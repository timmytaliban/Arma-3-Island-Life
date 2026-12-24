#include "..\..\script_macros.hpp"
/*
    File: fn_itemInfo.sqf

    Description:
    Fills an "Item Info" panel with the Item Type and Item Description of
    the virtual item selected in a list box. Reads itemType, itemTypeColour
    and itemDescription from Config_vItems.hpp.

    Works in any dialog that has an Item Info text control with idc 2026
    and list boxes whose lbData is the VirtualItems class name. Used by:
        - Player menu (player_inv.hpp)  - item list 2005
        - Virtual shop (shop_items.hpp) - shop list 2401, player list 2402
        - Trunk / storage menu (trunk.hpp) - storage list 3502, player list 3503

    PARAMETERS:
        0: CONTROL - The list box (as passed by onLBSelChanged)
        1: NUMBER  - Selected index (-1 resets the panel)

    Called by the lists' onLBSelChanged events, and with index -1 by
    fn_p_updateMenu.sqf / fn_virt_update.sqf / fn_vehInventory.sqf to reset the panel after the
    lists are refreshed.
*/
disableSerialization;

params [
    ["_list", controlNull, [controlNull]],
    ["_index", -1, [0]]
];
if (isNull _list) exitWith {};

private _infoText = (ctrlParent _list) displayCtrl 2026;
if (isNull _infoText) exitWith {};

private _item = if (_index < 0) then {""} else {_list lbData _index};

private _content = if (_item isEqualTo "" || {!isClass (missionConfigFile >> "VirtualItems" >> _item)}) then {
    private _hint = text localize "STR_PM_ItemInfo_None";
    _hint setAttributes ["color", "#9A9A9A", "size", "0.9"];
    composeText [_hint]
} else {
    // Fall back to the defaults if an item is missing any of the entries
    private _type = M_CONFIG(getText,"VirtualItems",_item,"itemType");
    if (_type isEqualTo "") then {_type = "Item";};
    if (isLocalized _type) then {_type = localize _type;};

    private _description = M_CONFIG(getText,"VirtualItems",_item,"itemDescription");
    if (_description isEqualTo "") then {_description = "Item Description";};
    if (isLocalized _description) then {_description = localize _description;};

    private _colour = toLower (M_CONFIG(getText,"VirtualItems",_item,"itemTypeColour"));
    _colour = switch (true) do {
        case (_colour isEqualTo "orange"): {"#FFA31A"};
        case (_colour isEqualTo "red"): {"#FF3B3B"};
        case ((_colour select [0,1]) isEqualTo "#"): {_colour};
        default {"#FFFFFF"}; // "white" or anything unrecognised
    };

    // Built with composeText instead of parseText so descriptions can safely
    // contain characters like < > & without breaking the formatting
    private _typeLabel = text format ["%1 ", localize "STR_PM_ItemType"];
    _typeLabel setAttributes ["color", "#B5B5B5", "size", "0.95"];

    private _typeValue = text _type;
    _typeValue setAttributes ["color", _colour, "size", "0.95", "font", "RobotoCondensedBold"];

    private _descText = text _description;
    _descText setAttributes ["color", "#E0E0E0", "size", "0.85"];

    composeText [_typeLabel, _typeValue, lineBreak, lineBreak, _descText]
};

_infoText ctrlSetStructuredText _content;

// Grow the text control to fit long descriptions so the panel can scroll
// (never smaller than the panel it sits in, minus the top/bottom padding)
private _minHeight = ((ctrlPosition (ctrlParentControlsGroup _infoText)) select 3) - 0.01;
private _pos = ctrlPosition _infoText;
_pos set [3, (ctrlTextHeight _infoText) max _minHeight];
_infoText ctrlSetPosition _pos;
_infoText ctrlCommit 0;
