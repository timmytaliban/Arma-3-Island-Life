/*
    Admin Compensate dialog (opened from the admin menu).
        Left  - Amount box and the Self / Cash / Bank buttons (fn_adminCompensate.sqf)
        Right - Online player list (9923), filled by fn_adminCompMenu.sqf
*/
class Life_Admin_Compensate {
    idd = 9920;
    name= "life_admin_compensate_give";
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "[] spawn life_fnc_adminCompMenu;";

    class controlsBackground {
        class Life_RscTitleBackground: Life_RscText {
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            idc = -1;
            text = "$STR_Admin_Compensate";
            x = 0.35 * safezoneW + safezoneX;
            y = 0.33 * safezoneH + safezoneY;
            w = 0.3 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class MainBackground: Life_RscText {
            colorBackground[] = {0, 0, 0, 0.7};
            idc = -1;
            x = 0.35 * safezoneW + safezoneX;
            y = 0.352 * safezoneH + safezoneY;
            w = 0.3 * safezoneW;
            h = 0.3 * safezoneH;
        };

        class PlayersHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_Admin_Players";
            x = 0.5025 * safezoneW + safezoneX;
            y = 0.36 * safezoneH + safezoneY;
            w = 0.14 * safezoneW;
            h = 0.022 * safezoneH;
        };
    };

    class controls {
        class InfoMsg: Life_RscStructuredText {
            idc = 9921;
            text = "";
            x = 0.3575 * safezoneW + safezoneX;
            y = 0.36 * safezoneH + safezoneY;
            w = 0.14 * safezoneW;
            h = 0.05 * safezoneH;
        };

        class AdminCompensTex: Life_RscEdit {
            idc = 9922;
            text = "";
            x = 0.3575 * safezoneW + safezoneX;
            y = 0.415 * safezoneH + safezoneY;
            w = 0.14 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class ButtonSelf: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Admin_CompSelf";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            tooltip = "$STR_Admin_CompSelf_Tip";
            onButtonClick = "[""self""] spawn life_fnc_adminCompensate;";
            x = 0.3575 * safezoneW + safezoneX;
            y = 0.46 * safezoneH + safezoneY;
            w = 0.14 * safezoneW;
            h = 0.028 * safezoneH;
        };

        class ButtonCash: ButtonSelf {
            text = "$STR_Admin_CompCash";
            tooltip = "$STR_Admin_CompCash_Tip";
            onButtonClick = "[""cash""] spawn life_fnc_adminCompensate;";
            y = 0.495 * safezoneH + safezoneY;
        };

        class ButtonBank: ButtonSelf {
            text = "$STR_Admin_CompBank";
            tooltip = "$STR_Admin_CompBank_Tip";
            onButtonClick = "[""bank""] spawn life_fnc_adminCompensate;";
            y = 0.53 * safezoneH + safezoneY;
        };

        class PlayerList: Life_RscListBox {
            idc = 9923;
            text = "";
            sizeEx = 0.035;
            x = 0.5025 * safezoneW + safezoneX;
            y = 0.385 * safezoneH + safezoneY;
            w = 0.14 * safezoneW;
            h = 0.255 * safezoneH;
        };

        class AdminCloseComp: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = 0.3575 * safezoneW + safezoneX;
            y = 0.612 * safezoneH + safezoneY;
            w = 0.14 * safezoneW;
            h = 0.028 * safezoneH;
        };
    };
};
