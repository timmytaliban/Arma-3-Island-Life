#include "player_sys.sqf"

// Horizontal offset / total width of the player menu. The menu was widened by 0.29 for the
// Item Info panel and shifted left by half of that so it stays centred on screen.
#define PMENU_OFFSET_X (-0.145)
#define PMENU_WIDTH (0.8 + 0.29)

// Bottom button row: 6 equal slots across the full menu width, flush along the bottom.
// Slot order: Close, Cell Phone, My Gang / Police Menu, Keys, Settings, Sync Data
// (Admin Menu sits in the title bar, next to "Player Menu")
#define PMENU_BTN_GAP 0.0025
#define PMENU_BTN_PITCH ((PMENU_WIDTH + PMENU_BTN_GAP) / 6)
#define PMENU_BTN_W (PMENU_BTN_PITCH - PMENU_BTN_GAP)
#define PMENU_BTN_Y (0.8 - (1 / 25))

class playerSettings {
    idd = playersys_DIALOG;
    movingEnable = 1;
    enableSimulation = 1;

    class controlsBackground {
        class Life_RscTitleBackground: Life_RscText {
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            idc = -1;
            x = PMENU_OFFSET_X + 0.1;
            y = 0.2;
            w = PMENU_WIDTH;
            h = (1 / 25);
        };

        class MainBackground: Life_RscText {
            colorBackground[] = {0, 0, 0, 0.7};
            idc = -1;
            x = PMENU_OFFSET_X + 0.1;
            y = 0.2 + (11 / 250);
            w = PMENU_WIDTH;
            h = 0.6 - (22 / 250);
        };

        class Title: Life_RscTitle {
            colorBackground[] = {0, 0, 0, 0};
            idc = -1;
            text = "$STR_PM_Title";
            x = PMENU_OFFSET_X + 0.1;
            y = 0.2;
            w = PMENU_WIDTH;
            h = (1 / 25);
        };

        class moneyStatusInfo: Life_RscStructuredText {
            idc = 2015;
            sizeEx = 0.020;
            text = "";
            x = PMENU_OFFSET_X + 0.105;
            y = 0.30;
            w = 0.3;
            h = 0.6;
        };

        class PlayersName: Title {
            idc = carry_weight;
            style = 1;
            text = "";
        };
    };

    class controls {
        class itemHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_PM_cItems";
            sizeEx = 0.04;
            x = PMENU_OFFSET_X + 0.62;
            y = 0.26;
            w = 0.275;
            h = 0.04;
        };

        class licenseHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_PM_Licenses";
            sizeEx = 0.04;
            x = PMENU_OFFSET_X + 0.336;
            y = 0.26;
            w = 0.275;
            h = 0.04;
        };

        class moneySHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_PM_MoneyStats";
            sizeEx = 0.04;
            x = PMENU_OFFSET_X + 0.11;
            y = 0.26;
            w = 0.219;
            h = 0.04;
        };

        class itemList: Life_RscListBox {
            idc = item_list;
            sizeEx = 0.030;
            x = PMENU_OFFSET_X + 0.62;
            y = 0.30;
            w = 0.275;
            h = 0.3;
            onLBSelChanged = "_this call life_fnc_itemInfo;";
        };

        class itemInfoHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_PM_ItemInfo";
            sizeEx = 0.04;
            x = PMENU_OFFSET_X + 0.905;
            y = 0.26;
            w = 0.275;
            h = 0.04;
        };

        class itemInfoBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {0, 0, 0, 0.4};
            text = "";
            x = PMENU_OFFSET_X + 0.905;
            y = 0.30;
            w = 0.275;
            h = 0.38;
        };

        // Scrollable so long descriptions don't get cut off. Filled by fn_itemInfo.sqf
        class itemInfoGroup: Life_RscControlsGroup {
            idc = 2027;
            x = PMENU_OFFSET_X + 0.905;
            y = 0.30;
            w = 0.275;
            h = 0.38;

            class Controls {
                class itemInfoText: Life_RscStructuredText {
                    idc = 2026;
                    text = "";
                    x = 0.005;
                    y = 0.005;
                    w = 0.245;
                    h = 0.37;
                };
            };
        };

        class moneyEdit: Life_RscEdit {
            idc = 2018;
            text = "1";
            sizeEx = 0.030;
            x = PMENU_OFFSET_X + 0.12;
            y = 0.42;
            w = 0.18;
            h = 0.03;
        };

        class NearPlayers: Life_RscCombo {
            idc = 2022;
            x = PMENU_OFFSET_X + 0.12;
            y = 0.46;
            w = 0.18;
            h = 0.03;
        };

        class moneyDrop: Life_RscButtonMenu {
            idc = 2001;
            text = "$STR_Global_Give";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[] call life_fnc_giveMoney";
            sizeEx = 0.025;
            x = PMENU_OFFSET_X + 0.12;
            y = 0.50;
            w = 0.088;
            h = 0.036;
        };

        //Drops the typed amount of cash on the ground (fn_dropMoney.sqf)
        class moneyDropGround: moneyDrop {
            idc = 2028;
            text = "$STR_Global_Drop";
            onButtonClick = "[] call life_fnc_dropMoney";
            x = PMENU_OFFSET_X + 0.212;
        };

        class itemEdit: Life_RscEdit {
            idc = item_edit;
            text = "1";
            sizeEx = 0.030;
            x = PMENU_OFFSET_X + 0.62;
            y = 0.61;
            w = 0.275;
            h = 0.03;

        };

        class iNearPlayers: Life_RscCombo {
            idc = 2023;
            x = PMENU_OFFSET_X + 0.62;
            y = 0.65;
            w = 0.275;
            h = 0.03;
        };

        class GiveButton: Life_RscButtonMenu {
            idc = 2002;
            text = "$STR_Global_Give";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[] call life_fnc_giveItem;";
            x = PMENU_OFFSET_X + 0.475;
            y = 0.70;
            w = (5.25 / 40);
            h = (1 / 25);
        };

        class DropButton: Life_RscButtonMenu {
            idc = 2025;
            text = "$STR_Global_Drop";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[] call life_fnc_dropItem;";
            x = PMENU_OFFSET_X + 0.62;
            y = 0.70;
            w = (5.25 / 40);
            h = (1 / 25);
        };

        class UseButton: Life_RscButtonMenu {
            text = "$STR_Global_Use";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[] call life_fnc_useItem;";
            x = PMENU_OFFSET_X + 0.33;
            y = 0.70;
            w = (5.25 / 40);
            h = (1 / 25);
        };

        class DestroyButton: Life_RscButtonMenu {
            text = "$STR_Global_Destroy";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[] call life_fnc_removeItem;";
            x = PMENU_OFFSET_X + 0.765;
            y = 0.70;
            w = (5.25 / 40);
            h = (1 / 25);
        };

        class ButtonClose: Life_RscButtonMenu {
            idc = -1;
            //shortcuts[] = {0x00050000 + 2};
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = PMENU_OFFSET_X + 0.1 + (0 * PMENU_BTN_PITCH);
            y = PMENU_BTN_Y;
            w = PMENU_BTN_W;
            h = (1 / 25);
        };

        class ButtonSettings: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Global_Settings";
            onButtonClick = "[] call life_fnc_settingsMenu;";
            x = PMENU_OFFSET_X + 0.1 + (4 * PMENU_BTN_PITCH);
            y = PMENU_BTN_Y;
            w = PMENU_BTN_W;
            h = (1 / 25);
        };

        class ButtonMyGang: Life_RscButtonMenu {
            idc = 2011;
            text = "$STR_PM_MyGang";
            onButtonClick = "if (isNil ""life_action_gangInUse"") then {if (isNil {(group player) getVariable ""gang_owner""}) then {createDialog ""Life_Create_Gang_Diag"";} else {[] spawn life_fnc_gangMenu;};};";
            x = PMENU_OFFSET_X + 0.1 + (2 * PMENU_BTN_PITCH);
            y = PMENU_BTN_Y;
            w = PMENU_BTN_W;
            h = (1 / 25);
        };

        class Licenses_Menu : Life_RscControlsGroup {
            idc = -1;
            w = 0.28;
            h = 0.38;
            x = PMENU_OFFSET_X + 0.34;
            y = 0.30;

            class Controls {
                class Life_Licenses: Life_RscStructuredText {
                    idc = 2014;
                    sizeEx = 0.020;
                    text = "";
                    x = 0;
                    y = 0;
                    w = 0.27;
                    h = 0.65;
                };
            };
        };

        class ButtonGangList: Life_RscButtonMenu {
            idc = 2012;
            text = "$STR_PM_PoliceMenu";
            onButtonClick = "closeDialog 0; createDialog ""life_police_menu"";"; //Police Menu (core\police); its Wanted List command opens the wanted menu
            x = PMENU_OFFSET_X + 0.1 + (2 * PMENU_BTN_PITCH);
            y = PMENU_BTN_Y;
            w = PMENU_BTN_W;
            h = (1 / 25);
        };

        class ButtonKeys: Life_RscButtonMenu {
            idc = 2013;
            text = "$STR_PM_KeyChain";
            onButtonClick = "createDialog ""Life_key_management"";";
            x = PMENU_OFFSET_X + 0.1 + (3 * PMENU_BTN_PITCH);
            y = PMENU_BTN_Y;
            w = PMENU_BTN_W;
            h = (1 / 25);
        };

        class ButtonCell: Life_RscButtonMenu {
            idc = 2024;
            text = "$STR_PM_CellPhone";
            onButtonClick = "createDialog ""Life_cell_phone"";";
            x = PMENU_OFFSET_X + 0.1 + (1 * PMENU_BTN_PITCH);
            y = PMENU_BTN_Y;
            w = PMENU_BTN_W;
            h = (1 / 25);
        };

        class ButtonAdminMenu: Life_RscButtonMenu {
            idc = 2021;
            text = "$STR_PM_AdminMenu";
            onButtonClick = "closeDialog 0; createDialog ""life_admin_menu"";"; //The admin menu (one menu for every admin level)
            x = PMENU_OFFSET_X + 0.1 + 0.2; //Next to the "Player Menu" title (room for longer translations)
            y = 0.2 + 0.002;
            w = (6.25 / 40);
            h = (1 / 25) - 0.004;
        };

        class ButtonSyncData: Life_RscButtonMenu {
            idc = -1;
            //shortcuts[] = {0x00050000 + 2};
            text = "$STR_PM_SyncData";
            onButtonClick = "[] call SOCK_fnc_syncData;";
            x = PMENU_OFFSET_X + 0.1 + (5 * PMENU_BTN_PITCH);
            y = PMENU_BTN_Y;
            w = PMENU_BTN_W;
            h = (1 / 25);
        };

        //Hover spots over the HUD's 3 buff icons (hud_stats.hpp: Life_RscBuffBack_1-3, same positions): hovering one
        //shows the buff, time left and effects in the box above them (BuffInfo, fn_buffTooltips.sqf). Invisible; only there while this menu is open,
        //because the HUD itself can't be hovered
        class BuffHover_1: Life_RscButton {
            idc = 2040;
            onMouseEnter = "life_buff_hover = 0;";
            onMouseExit = "if (life_buff_hover isEqualTo 0) then {life_buff_hover = -1;};";
            type = 1; //CT_BUTTON (Life_RscButton doesn't set a type)
            text = "";
            tooltip = "";
            colorBackground[] = {0,0,0,0};
            colorBackgroundActive[] = {1,1,1,0.08};
            colorBackgroundDisabled[] = {0,0,0,0};
            colorFocused[] = {0,0,0,0};
            colorShadow[] = {0,0,0,0};
            colorBorder[] = {0,0,0,0};
            offsetX = 0;
            offsetY = 0;
            offsetPressedX = 0;
            offsetPressedY = 0;
            soundEnter[] = {"",0,1};
            soundPush[] = {"",0,1};
            soundClick[] = {"",0,1};
            soundEscape[] = {"",0,1};
            x = 0.5885 * safezoneW + safezoneX;
            y = 0.966667 * safezoneH + safezoneY;
            w = 0.025 * safezoneH;
            h = 0.0333333 * safezoneH;
        };
        class BuffHover_2: BuffHover_1 {
            idc = 2041;
            onMouseEnter = "life_buff_hover = 1;";
            onMouseExit = "if (life_buff_hover isEqualTo 1) then {life_buff_hover = -1;};";
            x = 0.5885 * safezoneW + safezoneX + 1 * (0.025 * safezoneH + 0.003 * safezoneW);
        };
        class BuffHover_3: BuffHover_1 {
            idc = 2042;
            onMouseEnter = "life_buff_hover = 2;";
            onMouseExit = "if (life_buff_hover isEqualTo 2) then {life_buff_hover = -1;};";
            x = 0.5885 * safezoneW + safezoneX + 2 * (0.025 * safezoneH + 0.003 * safezoneW);
        };

        //Hover spot over the HUD's Emergency Status (hud_stats.hpp Life_RscEsms, same position) and its box above it
        class EsmsHover: BuffHover_1 {
            idc = 2044;
            onMouseEnter = "life_buff_hover = 10;";
            onMouseExit = "if (life_buff_hover isEqualTo 10) then {life_buff_hover = -1;};";
            x = 0.85 * safezoneW + safezoneX;
            y = 0.966667 * safezoneH + safezoneY;
            w = 0.145 * safezoneW;
            h = 0.0333333 * safezoneH;
        };
        class EsmsInfo: Life_RscStructuredText {
            idc = 2045;
            text = "";
            colorBackground[] = {0,0,0,0.75};
            x = 0.8 * safezoneW + safezoneX;
            y = 0.9 * safezoneH + safezoneY;
            w = 0.195 * safezoneW;
            h = 0.06 * safezoneH;
        };

        //Box above the buff icons while one is hovered: name, time left, effects (green helps, red hurts). fn_buffTooltips.sqf
        //sizes it to fit and keeps its bottom just above the icons
        class BuffInfo: Life_RscStructuredText {
            idc = 2043;
            text = "";
            colorBackground[] = {0,0,0,0.75};
            x = 0.5885 * safezoneW + safezoneX;
            y = 0.9 * safezoneH + safezoneY;
            w = 0.16 * safezoneW;
            h = 0.06 * safezoneH;
        };
    };
};
