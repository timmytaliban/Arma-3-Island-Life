/*
    Admin Debug Console (opened from the admin menu, level 5).
    Replaces the vanilla RscDisplayDebugPublic, which needs enableDebugConsole
    and BIS_fnc_debugConsoleExec (blocked by CfgRemoteExec) to work.
    Handled by fn_adminDebugExec.sqf; Server / Global go through the server
    (TON_fnc_adminDebugExec), which checks the admin level in the database.
*/
#define DBG_X(N) (N * safezoneW + safezoneX)
#define DBG_Y(N) (N * safezoneH + safezoneY)
#define DBG_BTN_W 0.0925

class Life_Admin_Debug {
    idd = 9940;
    name = "life_admin_debug";
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "[""init""] spawn life_fnc_adminDebugExec;";

    class controlsBackground {
        class Life_RscTitleBackground: Life_RscText {
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            idc = -1;
            text = "$STR_Admin_DebugTitle";
            x = DBG_X(0.3);
            y = DBG_Y(0.25);
            w = 0.4 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class MainBackground: Life_RscText {
            colorBackground[] = {0, 0, 0, 0.7};
            idc = -1;
            x = DBG_X(0.3);
            y = DBG_Y(0.272);
            w = 0.4 * safezoneW;
            h = 0.48 * safezoneH;
        };

        class CodeHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_Admin_DebugCode";
            x = DBG_X(0.3075);
            y = DBG_Y(0.28);
            w = 0.385 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class ResultHeader: CodeHeader {
            text = "$STR_Admin_DebugResult";
            y = DBG_Y(0.57);
        };
    };

    class controls {
        //Code to run (multi-line, with script command auto-complete)
        class CodeEdit: Life_RscEdit {
            idc = 9941;
            text = "";
            style = 16; //ST_MULTI
            autocomplete = "scripting";
            font = "EtelkaMonospacePro";
            sizeEx = 0.028;
            colorBackground[] = {0, 0, 0, 0.6};
            x = DBG_X(0.3075);
            y = DBG_Y(0.305);
            w = 0.385 * safezoneW;
            h = 0.22 * safezoneH;
        };

        class ButtonLocal: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Admin_DebugLocal";
            tooltip = "$STR_Admin_DebugLocal_Tip";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[""local""] call life_fnc_adminDebugExec;";
            x = DBG_X(0.3075);
            y = DBG_Y(0.533);
            w = DBG_BTN_W * safezoneW;
            h = 0.028 * safezoneH;
        };

        class ButtonServer: ButtonLocal {
            text = "$STR_Admin_DebugServer";
            tooltip = "$STR_Admin_DebugServer_Tip";
            onButtonClick = "[""server""] call life_fnc_adminDebugExec;";
            x = DBG_X(0.405);
        };

        class ButtonGlobal: ButtonLocal {
            text = "$STR_Admin_DebugGlobal";
            tooltip = "$STR_Admin_DebugGlobal_Tip";
            onButtonClick = "[""global""] call life_fnc_adminDebugExec;";
            x = DBG_X(0.5025);
        };

        class ButtonClear: ButtonLocal {
            text = "$STR_Admin_DebugClear";
            tooltip = "";
            onButtonClick = "[""clear""] call life_fnc_adminDebugExec;";
            x = DBG_X(0.6);
        };

        //Result of the last Local / Server exec (read-only, can be selected and copied)
        class ResultEdit: CodeEdit {
            idc = 9942;
            canModify = 0;
            autocomplete = "";
            y = DBG_Y(0.595);
            h = 0.11 * safezoneH;
        };

        class ButtonClose: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = DBG_X(0.6);
            y = DBG_Y(0.715);
            w = DBG_BTN_W * safezoneW;
            h = 0.028 * safezoneH;
        };
    };
};
