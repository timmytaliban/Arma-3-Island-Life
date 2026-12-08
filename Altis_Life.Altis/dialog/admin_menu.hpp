/*
    Admin menu layout:
        Left   - Command list (2912), filled by fn_adminMenu.sqf based on admin level.
                 Double-click a command, or select it and press Execute, to run it.
        Centre - Selected player's info (2903), filled by fn_adminQuery / fn_adminInfo.
                 Swapped for the Virtual Items or License panels by fn_adminSetPanel.sqf.
        Right  - Online player list (2902). Commands act on the player selected here.
*/
class life_admin_menu {
    idd = 2900;
    name= "life_admin_menu";
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "[] spawn life_fnc_adminMenu;";

    class controlsBackground {
        class MainBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {0,0,0,0.7};
            x = 0.2675 * safezoneW + safezoneX;
            y = 0.182 * safezoneH + safezoneY;
            w = 0.465 * safezoneW;
            h = 0.658 * safezoneH;
        };

        class Life_RscTitleBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            text = "";
            x = 0.2675 * safezoneW + safezoneX;
            y = 0.16 * safezoneH + safezoneY;
            w = 0.465 * safezoneW;
            h = 0.022 * safezoneH;
        };

        //Title text, left end of the title bar (the Super Admin Menu button follows it)
        class Life_RscTitleText: Life_RscText {
            idc = -1;
            text = "$STR_Admin_Title";
            x = 0.2675 * safezoneW + safezoneX;
            y = 0.16 * safezoneH + safezoneY;
            w = 0.065 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class CommandsHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_Admin_Commands";
            x = 0.275 * safezoneW + safezoneX;
            y = 0.19 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class InfoHeader: Life_RscText {
            idc = 2917; //Text switches to "Virtual Items" in item mode (fn_adminVItems.sqf)
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_Admin_PlayerInfo";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.19 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class PlayersHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_Admin_Players";
            x = 0.605 * safezoneW + safezoneX;
            y = 0.19 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = 0.022 * safezoneH;
        };
    };

    class controls {
        //Left: scrollable command list
        class CommandList_Admin: Life_RscListBox {
            idc = 2912;
            text = "";
            sizeEx = 0.035;
            onLBDblClick = "[] call life_fnc_adminExecute;";
            x = 0.275 * safezoneW + safezoneX;
            y = 0.215 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = 0.58 * safezoneH;
        };

        //Centre: selected player's info.
        //Top rows: Name / Steam Name / Steam ID in read-only boxes (select + Ctrl+C to copy), then Wanted.
        //Filled by fn_adminInfo.sqf and fn_adminWantedResult.sqf
        class InfoRowsBg_Admin: Life_RscText {
            idc = 2934;
            text = "";
            colorBackground[] = {0,0,0,0.7};
            x = 0.4 * safezoneW + safezoneX;
            y = 0.215 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.135 * safezoneH;
        };

        class InfoNameLabel_Admin: Life_RscText {
            idc = 2930;
            text = "$STR_Admin_InfoName";
            colorText[] = {0.71,0.71,0.71,1};
            sizeEx = 0.03;
            x = 0.402 * safezoneW + safezoneX;
            y = 0.218 * safezoneH + safezoneY;
            w = 0.05 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class InfoName_Admin: Life_RscEdit {
            idc = 2927;
            text = "";
            canModify = 0;
            sizeEx = 0.03;
            colorBackground[] = {0,0,0,0.5};
            x = 0.453 * safezoneW + safezoneX;
            y = 0.218 * safezoneH + safezoneY;
            w = 0.145 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class InfoSteamLabel_Admin: InfoNameLabel_Admin {
            idc = 2931;
            text = "$STR_Admin_InfoSteam";
            y = 0.251 * safezoneH + safezoneY;
        };

        class InfoSteam_Admin: InfoName_Admin {
            idc = 2928;
            y = 0.251 * safezoneH + safezoneY;
        };

        class InfoUIDLabel_Admin: InfoNameLabel_Admin {
            idc = 2932;
            text = "$STR_Admin_InfoUID";
            y = 0.284 * safezoneH + safezoneY;
        };

        class InfoUID_Admin: InfoName_Admin {
            idc = 2929;
            y = 0.284 * safezoneH + safezoneY;
        };

        class InfoWanted_Admin: Life_RscStructuredText {
            idc = 2933;
            text = "";
            x = 0.402 * safezoneW + safezoneX;
            y = 0.318 * safezoneH + safezoneY;
            w = 0.196 * safezoneW;
            h = 0.03 * safezoneH;
        };

        //Side, money, gear and virtual inventory. Scrollable; fn_adminInfo.sqf grows the text to fit
        class PlayerBInfoBg: Life_RscText {
            idc = 2960;
            text = "";
            colorBackground[] = {0,0,0,0.7};
            x = 0.4 * safezoneW + safezoneX;
            y = 0.35 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.445 * safezoneH;
        };

        class PlayerBInfoGroup: Life_RscControlsGroup {
            idc = 2959;
            x = 0.4 * safezoneW + safezoneX;
            y = 0.35 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.445 * safezoneH;

            class Controls {
                class PlayerBInfo: Life_RscStructuredText {
                    idc = 2903;
                    text = "";
                    x = 0;
                    y = 0;
                    w = 0.185 * safezoneW;
                    h = 0.445 * safezoneH;
                };
            };
        };

        //Centre (Virtual Items mode): item list, quantity, Spawn / Give.
        //Hidden until the Virtual Items command is run (fn_adminVItems.sqf)
        class VItemList_Admin: Life_RscListBox {
            idc = 2913;
            text = "";
            sizeEx = 0.035;
            x = 0.4 * safezoneW + safezoneX;
            y = 0.215 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.46 * safezoneH;
        };

        //Search box on the right of the title bar: filters the list as you type (fn_adminVItems.sqf "filter")
        class VItemSearch_Admin: Life_RscEdit {
            idc = 3039;
            text = "";
            tooltip = "$STR_Admin_VItemsSearch_Tip";
            onKeyUp = "[""filter""] call life_fnc_adminVItems;";
            x = 0.51 * safezoneW + safezoneX;
            y = 0.1905 * safezoneH + safezoneY;
            w = 0.0895 * safezoneW;
            h = 0.021 * safezoneH;
        };

        class VItemAmount_Admin: Life_RscEdit {
            idc = 2914;
            text = "1";
            tooltip = "$STR_Admin_VItemsAmount_Tip";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.682 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class VItemSpawn_Admin: Life_RscButtonMenu {
            idc = 2915;
            text = "$STR_Admin_VItemsSpawn";
            tooltip = "$STR_Admin_VItemsSpawn_Tip";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[""spawn""] call life_fnc_adminVItems;";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.72 * safezoneH + safezoneY;
            w = 0.0975 * safezoneW;
            h = 0.028 * safezoneH;
        };

        class VItemGive_Admin: VItemSpawn_Admin {
            idc = 2916;
            text = "$STR_Admin_VItemsGive";
            tooltip = "$STR_Admin_VItemsGive_Tip";
            onButtonClick = "[""give""] call life_fnc_adminVItems;";
            x = 0.5025 * safezoneW + safezoneX;
        };

        class VItemClose_Admin: VItemSpawn_Admin {
            idc = 2918;
            text = "$STR_Global_CloseMenu";
            tooltip = "$STR_Admin_LicenseClose_Tip";
            onButtonClick = "[""info""] call life_fnc_adminSetPanel;";
            y = 0.755 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
        };

        //Centre (License mode): selected player's licenses, Give / Remove.
        //Hidden until the License Menu command is run (fn_adminLicenses.sqf)
        class LicenseList_Admin: VItemList_Admin {
            idc = 2919;
            h = 0.5 * safezoneH;
        };

        class LicenseGive_Admin: VItemSpawn_Admin {
            idc = 2920;
            text = "$STR_Admin_LicenseGive";
            tooltip = "$STR_Admin_LicenseGive_Tip";
            onButtonClick = "[""give""] call life_fnc_adminLicenses;";
            y = 0.722 * safezoneH + safezoneY;
        };

        class LicenseRemove_Admin: LicenseGive_Admin {
            idc = 2921;
            text = "$STR_Admin_LicenseRemove";
            tooltip = "$STR_Admin_LicenseRemove_Tip";
            onButtonClick = "[""remove""] call life_fnc_adminLicenses;";
            x = 0.5025 * safezoneW + safezoneX;
        };

        class LicenseClose_Admin: VItemClose_Admin {
            idc = 2922;
            text = "$STR_Global_CloseMenu";
            tooltip = "$STR_Admin_LicenseClose_Tip";
        };

        //Centre (Blacklist mode): selected player's BLUFOR blacklist status, Blacklist / Remove.
        //Hidden until the Blacklist from BLUFOR command is run (fn_adminBlacklist.sqf)
        class BlacklistInfo_Admin: Life_RscStructuredText {
            idc = 2923;
            text = "";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.215 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.5 * safezoneH;
            colorBackground[] = {0,0,0,0.7};
        };

        class BlacklistSet_Admin: LicenseGive_Admin {
            idc = 2924;
            text = "$STR_Admin_BlacklistSet";
            tooltip = "$STR_Admin_BlacklistSet_Tip";
            onButtonClick = "[""set""] call life_fnc_adminBlacklist;";
        };

        class BlacklistRemove_Admin: LicenseRemove_Admin {
            idc = 2925;
            text = "$STR_Admin_BlacklistRemove";
            tooltip = "$STR_Admin_BlacklistRemove_Tip";
            onButtonClick = "[""remove""] call life_fnc_adminBlacklist;";
        };

        class BlacklistClose_Admin: VItemClose_Admin {
            idc = 2926;
            text = "$STR_Global_CloseMenu";
            tooltip = "$STR_Admin_LicenseClose_Tip";
        };

        //Centre (Level mode): selected player's cop or medic level, a dropdown of levels, Set Level.
        //Hidden until Set BLUFOR Lvl / Set INDEP Lvl is run (fn_adminSetLevel.sqf)
        class LevelInfo_Admin: BlacklistInfo_Admin {
            idc = 2935;
            h = 0.457 * safezoneH;
        };

        class LevelCombo_Admin: Life_RscCombo {
            idc = 2936;
            x = 0.4 * safezoneW + safezoneX;
            y = 0.682 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class LevelSet_Admin: VItemClose_Admin {
            idc = 2937;
            text = "$STR_Admin_LevelSet";
            tooltip = "$STR_Admin_LevelSet_Tip";
            onButtonClick = "[""set"",life_admin_levelMode] call life_fnc_adminSetLevel;";
            y = 0.72 * safezoneH + safezoneY;
        };

        class LevelClose_Admin: VItemClose_Admin {
            idc = 2938;
            text = "$STR_Global_CloseMenu";
            tooltip = "$STR_Admin_LicenseClose_Tip";
        };

        //Centre (Player Virtual Items mode): the selected player's virtual items with tick boxes
        //(double-click to tick), a quantity, a short justification and Remove.
        //Hidden until the Player Virtual Items command is run (fn_adminPlayerItems.sqf)
        class PItemList_Admin: VItemList_Admin {
            idc = 2961;
            onLBDblClick = "[""tick""] call life_fnc_adminPlayerItems;";
            h = 0.4 * safezoneH;
        };

        class PItemAmount_Admin: VItemAmount_Admin {
            idc = 2962;
            tooltip = "$STR_Admin_PItemsAmount_Tip";
            y = 0.622 * safezoneH + safezoneY;
        };

        class PItemJustifyHeader_Admin: Life_RscText {
            idc = 2965;
            text = "$STR_Police_RvJustification";
            colorText[] = {0.71,0.71,0.71,1};
            sizeEx = 0.03;
            x = 0.4 * safezoneW + safezoneX;
            y = 0.655 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class PItemJustify_Admin: Life_RscEdit {
            idc = 2966;
            text = "";
            maxChars = 100;
            tooltip = "$STR_Admin_PItemsJustify_Tip";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.68 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class PItemRemove_Admin: VItemClose_Admin {
            idc = 2963;
            text = "$STR_Admin_PItemsRemove";
            tooltip = "$STR_Admin_PItemsRemove_Tip";
            onButtonClick = "[""remove""] call life_fnc_adminPlayerItems;";
            y = 0.72 * safezoneH + safezoneY;
        };

        class PItemClose_Admin: VItemClose_Admin {
            idc = 2964;
        };

        //Centre: ESP, Comp, Weather / Time, Admin Logs, Jail panels (shared with the Super Admin Menu)
        #define AP_LEFT 0.4
        #define AP_WIDTH 0.2
        #define AP_TOP 0.215
        #include "admin_panels.hpp"
        #undef AP_LEFT
        #undef AP_WIDTH
        #undef AP_TOP

        //Right: scrollable list of online players
        class PlayerList_Admin: Life_RscListBox {
            idc = 2902;
            text = "";
            sizeEx = 0.035;
            //Also refreshes the License / Blacklist panel when one is open
            onLBSelChanged = "[_this] spawn life_fnc_adminQuery; if (life_admin_licenseMode) then {[""refresh""] call life_fnc_adminLicenses;}; if (life_admin_blacklistMode) then {[""refresh""] call life_fnc_adminBlacklist;}; if !(life_admin_levelMode isEqualTo """") then {[""refresh"",life_admin_levelMode] call life_fnc_adminSetLevel;}; if (life_admin_compMode) then {[""select""] spawn life_fnc_adminCompensate;}; if (life_admin_pitemsMode) then {[""refresh""] call life_fnc_adminPlayerItems;}; if (life_admin_jailMode) then {[""select""] call life_fnc_adminJail;}; if !(life_admin_moneyMode isEqualTo """") then {[""select""] call life_fnc_adminMoney;};";
            x = 0.605 * safezoneW + safezoneX;
            y = 0.215 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = 0.58 * safezoneH;
        };

        class ButtonExecute: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Admin_Execute";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[] call life_fnc_adminExecute;";
            x = 0.275 * safezoneW + safezoneX;
            y = 0.81 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class ButtonClose: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = 0.605 * safezoneW + safezoneX;
            y = 0.81 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = 0.022 * safezoneH;
        };

        //Title bar, right after the title text: Super Admin Menu (admin level 5 only; hidden for others by fn_adminMenu.sqf)
        class ButtonSuperAdmin: Life_RscButtonMenu {
            idc = 3004;
            text = "$STR_SA_Title";
            colorBackground[] = {0,0,0,0.5};
            onButtonClick = "[""open""] call life_fnc_superAdminMenu;";
            sizeEx = 0.03;
            x = 0.335 * safezoneW + safezoneX; //Right after the "Admin Menu" title text
            y = 0.16 * safezoneH + safezoneY;
            w = 0.0765 * safezoneW;
            h = 0.022 * safezoneH;
        };

        //Title bar, left of the X: reload this menu (fn_adminReload.sqf)
        class ButtonRefresh: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Admin_Refresh";
            tooltip = "$STR_Admin_Refresh_Tip";
            colorBackground[] = {0,0,0,0.5};
            onButtonClick = "[] spawn life_fnc_adminReload;";
            sizeEx = 0.03;
            x = 0.6675 * safezoneW + safezoneX;
            y = 0.16 * safezoneH + safezoneY;
            w = 0.05 * safezoneW;
            h = 0.022 * safezoneH;
        };

        //Small "X" in the top right corner of the title bar
        class ButtonCloseX: Life_RscButton {
            idc = -1;
            type = 1; //CT_BUTTON (Life_RscButton doesn't set a type)
            text = "X";
            tooltip = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            colorBackground[] = {0, 0, 0, 0};
            colorBackgroundActive[] = {0.8, 0.15, 0.15, 0.8};
            colorFocused[] = {0, 0, 0, 0};
            offsetX = 0;
            offsetY = 0;
            offsetPressedX = 0;
            offsetPressedY = 0;
            x = 0.7185 * safezoneW + safezoneX;
            y = 0.16 * safezoneH + safezoneY;
            w = 0.014 * safezoneW;
            h = 0.022 * safezoneH;
        };
    };
};
