/*
    Police Menu (cops, from the "Police Menu" button in the player menu).
    Same idea as the admin menu:
        Left   - Command list (9951), filled by fn_policeCommandList.sqf based on cop level.
                 Double-click a command, or select it and press Execute, to run it.
        Centre - Information panel (9953), across the rest of the menu.
        Database mode (fn_policeDatabase.sqf): the centre shrinks and a player list
                 appears on the right (Online / Wanted Players). The centre then shows
                 the selected player's record (9954) and session notes (9956), with a
                 box + button to add a note.
*/
#define PM_THEME_BG {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5}
#define PM_X(N) (N * safezoneW + safezoneX)
#define PM_Y(N) (N * safezoneH + safezoneY)

class life_police_menu {
    idd = 9950;
    name = "life_police_menu";
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "[""open""] spawn life_fnc_policeMenu;";

    class controlsBackground {
        class MainBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {0,0,0,0.7};
            x = PM_X(0.221);
            y = PM_Y(0.212);
            w = 0.558 * safezoneW;
            h = 0.6 * safezoneH;
        };

        class Life_RscTitleBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            text = "$STR_Police_Title";
            x = PM_X(0.221);
            y = PM_Y(0.19);
            w = 0.558 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class CommandsHeader: Life_RscText {
            idc = -1;
            colorBackground[] = PM_THEME_BG;
            text = "$STR_Admin_Commands";
            x = PM_X(0.2285);
            y = PM_Y(0.22);
            w = 0.12 * safezoneW;
            h = 0.022 * safezoneH;
        };

        //Width changes between wide (0.418) and Database mode (0.293), see fn_policeDatabase.sqf
        class InfoHeader: Life_RscText {
            idc = 9952;
            colorBackground[] = PM_THEME_BG;
            text = "$STR_Police_Info";
            x = PM_X(0.3535);
            y = PM_Y(0.22);
            w = 0.418 * safezoneW;
            h = 0.022 * safezoneH;
        };
    };

    class controls {
        //Left: scrollable command list
        class CommandList: Life_RscListBox {
            idc = 9951;
            text = "";
            sizeEx = 0.035;
            onLBDblClick = "[""execute""] call life_fnc_policeMenu;";
            x = PM_X(0.2285);
            y = PM_Y(0.245);
            w = 0.12 * safezoneW;
            h = 0.52 * safezoneH;
        };

        //Centre (wide): information panel
        class InfoPanel: Life_RscStructuredText {
            idc = 9953;
            text = "";
            x = PM_X(0.3535);
            y = PM_Y(0.245);
            w = 0.418 * safezoneW;
            h = 0.52 * safezoneH;
            colorBackground[] = {0,0,0,0.7};
        };

        //---------- Database mode (hidden until the Database command is run) ----------
        //Centre: the selected player's record. Scrollable (a long warrant list won't get cut off);
        //fn_policeDbInfo.sqf grows the text control to fit
        class DbInfoBg: Life_RscText {
            idc = 9963;
            text = "";
            colorBackground[] = {0,0,0,0.7};
            x = PM_X(0.3535);
            y = PM_Y(0.245);
            w = 0.293 * safezoneW;
            h = 0.308 * safezoneH;
        };

        class DbInfoGroup: Life_RscControlsGroup {
            idc = 9962;
            x = PM_X(0.3535);
            y = PM_Y(0.245);
            w = 0.293 * safezoneW;
            h = 0.308 * safezoneH;

            class Controls {
                class DbInfo: Life_RscStructuredText {
                    idc = 9954;
                    text = "";
                    x = 0.003 * safezoneW;
                    y = 0.003 * safezoneH;
                    w = 0.277 * safezoneW;
                    h = 0.3 * safezoneH;
                };
            };
        };

        class DbNotesHeader: Life_RscText {
            idc = 9955;
            colorBackground[] = PM_THEME_BG;
            text = "$STR_Police_DbNotes";
            x = PM_X(0.3535);
            y = PM_Y(0.558);
            w = 0.293 * safezoneW;
            h = 0.022 * safezoneH;
        };

        //Session notes, newest first: selectable, scrolling, each note wrapped onto as many rows as it needs
        class DbNotes: Life_RscListBox {
            idc = 9956;
            text = "";
            sizeEx = 0.032;
            x = PM_X(0.3535);
            y = PM_Y(0.583);
            w = 0.293 * safezoneW;
            h = 0.137 * safezoneH;
        };

        class DbNoteEdit: Life_RscEdit {
            idc = 9957;
            text = "";
            tooltip = "$STR_Police_DbNoteEdit_Tip";
            maxChars = 300;
            x = PM_X(0.3535);
            y = PM_Y(0.727);
            w = 0.228 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class DbNoteAdd: Life_RscButtonMenu {
            idc = 9958;
            text = "$STR_Police_DbAddNote";
            colorBackground[] = PM_THEME_BG;
            onButtonClick = "[""addnote""] call life_fnc_policeDatabase;";
            x = PM_X(0.5865);
            y = PM_Y(0.727);
            w = 0.06 * safezoneW;
            h = 0.03 * safezoneH;
        };

        //Right: player list, with Online / Wanted Players toggle above it
        class DbPlayers: Life_RscListBox {
            idc = 9959;
            text = "";
            sizeEx = 0.035;
            onLBSelChanged = "[""lookup""] call life_fnc_policeDatabase;";
            x = PM_X(0.6515);
            y = PM_Y(0.245);
            w = 0.12 * safezoneW;
            h = 0.52 * safezoneH;
        };

        class DbOnline: Life_RscButtonMenu {
            idc = 9960;
            text = "$STR_Police_DbOnline";
            colorBackground[] = PM_THEME_BG;
            onButtonClick = "[""online""] call life_fnc_policeDatabase;";
            x = PM_X(0.6515);
            y = PM_Y(0.22);
            w = 0.0575 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class DbWanted: DbOnline {
            idc = 9961;
            text = "$STR_Police_DbWanted";
            onButtonClick = "[""wanted""] call life_fnc_policeDatabase;";
            x = PM_X(0.714);
        };
        //-----------------------------------------------------------------------------

        //---------- Revoke License mode (hidden until the Revoke License command is run) ----------
        //Centre: the selected civilian's licenses, with tick boxes (double-click a row to tick / untick)
        class RvLicenses: Life_RscListBox {
            idc = 9971;
            text = "";
            sizeEx = 0.035;
            onLBDblClick = "[""tick""] call life_fnc_policeRevoke;"; //Double-click to tick / untick
            x = PM_X(0.3535);
            y = PM_Y(0.245);
            w = 0.293 * safezoneW;
            h = 0.37 * safezoneH;
        };

        class RvJustifyHeader: Life_RscText {
            idc = 9973;
            colorBackground[] = PM_THEME_BG;
            text = "$STR_Police_RvJustification";
            x = PM_X(0.3535);
            y = PM_Y(0.622);
            w = 0.293 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class RvJustify: Life_RscEdit {
            idc = 9972;
            text = "";
            style = 16; //Multi-line
            maxChars = 200;
            tooltip = "$STR_Police_RvJustification_Tip";
            x = PM_X(0.3535);
            y = PM_Y(0.647);
            w = 0.293 * safezoneW;
            h = 0.07 * safezoneH;
        };

        class RvButton: Life_RscButtonMenu {
            idc = 9974;
            text = "$STR_Police_RvButton";
            colorBackground[] = PM_THEME_BG;
            onButtonClick = "[""revoke""] spawn life_fnc_policeRevoke;";
            x = PM_X(0.3535);
            y = PM_Y(0.727);
            w = 0.293 * safezoneW;
            h = 0.03 * safezoneH;
        };

        //Right: online civilians
        class RvPlayersHeader: Life_RscText {
            idc = 9976;
            colorBackground[] = PM_THEME_BG;
            text = "$STR_Police_RvPlayers";
            x = PM_X(0.6515);
            y = PM_Y(0.22);
            w = 0.12 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class RvPlayers: Life_RscListBox {
            idc = 9970;
            text = "";
            sizeEx = 0.035;
            onLBSelChanged = "[""select""] call life_fnc_policeRevoke;";
            x = PM_X(0.6515);
            y = PM_Y(0.245);
            w = 0.12 * safezoneW;
            h = 0.52 * safezoneH;
        };
        //-----------------------------------------------------------------------------

        //"Close Menu" under the centre panel: closes Database / Revoke License, back to the Overview.
        //---------- Patrol Missions (hidden until the Patrol Missions command is run): status, Begin / End (fn_policePatrol.sqf) ----------
        class PatrolInfo: Life_RscStructuredText {
            idc = 9980;
            text = "";
            colorBackground[] = {0,0,0,0.4};
            x = PM_X(0.3535);
            y = PM_Y(0.245);
            w = 0.418 * safezoneW;
            h = 0.18 * safezoneH;
        };
        //Map: the patrol point is its marker (and a blue dot); Show Point centres on it
        class PatrolMap: Life_RscMapControl {
            idc = 9983;
            x = PM_X(0.3535);
            y = PM_Y(0.43);
            w = 0.418 * safezoneW;
            h = 0.295 * safezoneH;
            maxSatelliteAlpha = 0.75;
            alphaFadeStartScale = 1.15;
            alphaFadeEndScale = 1.29;
            onDraw = "if (life_police_patrolActive && {!(life_police_patrolMapPos isEqualTo [])}) then {(_this select 0) drawIcon ['\A3\ui_f\data\map\markers\military\dot_CA.paa',[0.2,0.5,1,1],life_police_patrolMapPos,20,20,0,'',0];};";
        };
        class PatrolBegin: Life_RscButtonMenu {
            idc = 9981;
            text = "$STR_Police_PatrolBegin";
            colorBackground[] = {0.15,0.6,0.2,0.75};
            onButtonClick = "[""begin""] call life_fnc_policePatrol;";
            x = PM_X(0.3535);
            y = PM_Y(0.735);
            w = 0.135 * safezoneW;
            h = 0.03 * safezoneH;
        };
        class PatrolShow: PatrolBegin {
            idc = 9984;
            text = "$STR_Police_PatrolShow";
            tooltip = "$STR_Police_PatrolShow_Tip";
            colorBackground[] = {0.25,0.45,0.75,0.75};
            onButtonClick = "[""show""] call life_fnc_policePatrol;";
            x = PM_X(0.495);
        };
        class PatrolEnd: PatrolBegin {
            idc = 9982;
            text = "$STR_Police_PatrolEnd";
            colorBackground[] = {0.7,0.15,0.15,0.75};
            onButtonClick = "[""end""] call life_fnc_policePatrol;";
            x = PM_X(0.6365);
        };

        //---------- Emergency Status (hidden until the Emergency Status command is run): state, pick one, justification, Declare / End (fn_esmsPanel.sqf) ----------
        class EsmsInfo: Life_RscStructuredText {
            idc = 9985;
            text = "";
            colorBackground[] = {0,0,0,0.4};
            x = PM_X(0.3535);
            y = PM_Y(0.245);
            w = 0.418 * safezoneW;
            h = 0.32 * safezoneH;
        };
        class EsmsState: Life_RscCombo {
            idc = 9986;
            tooltip = "$STR_ESMS_State_Tip";
            x = PM_X(0.3535);
            y = PM_Y(0.575);
            w = 0.418 * safezoneW;
            h = 0.03 * safezoneH;
        };
        class EsmsReasonLabel: Life_RscText {
            idc = 9987;
            text = "$STR_Police_RvJustification";
            colorText[] = {0.71,0.71,0.71,1};
            sizeEx = 0.03;
            x = PM_X(0.3535);
            y = PM_Y(0.612);
            w = 0.418 * safezoneW;
            h = 0.022 * safezoneH;
        };
        class EsmsReason: Life_RscEdit {
            idc = 9988;
            text = "";
            maxChars = 150;
            x = PM_X(0.3535);
            y = PM_Y(0.636);
            w = 0.418 * safezoneW;
            h = 0.03 * safezoneH;
        };
        class EsmsDeclare: Life_RscButtonMenu {
            idc = 9989;
            text = "$STR_ESMS_Declare";
            colorBackground[] = {0.15,0.6,0.2,0.75};
            onButtonClick = "[""declare""] spawn life_fnc_esmsPanel;";
            x = PM_X(0.3535);
            y = PM_Y(0.676);
            w = 0.205 * safezoneW;
            h = 0.03 * safezoneH;
        };
        class EsmsEnd: EsmsDeclare {
            idc = 9990;
            text = "$STR_ESMS_End";
            colorBackground[] = {0.7,0.15,0.15,0.75};
            onButtonClick = "[""end""] spawn life_fnc_esmsPanel;";
            x = PM_X(0.5665);
        };

        //---------- Police Logs (hidden until the Police Logs command is run): search box, list, the selected line in full, Refresh (fn_policeLogs.sqf) ----------
        class LogsSearch: Life_RscEdit {
            idc = 9991;
            text = "";
            tooltip = "$STR_PLog_Search_Tip";
            onKeyUp = "[""fill"",false] call life_fnc_policeLogs;";
            x = PM_X(0.3535);
            y = PM_Y(0.245);
            w = 0.418 * safezoneW;
            h = 0.03 * safezoneH;
        };
        class LogsList: Life_RscListBox {
            idc = 9992;
            text = "";
            sizeEx = 0.03;
            onLBSelChanged = "[""select"",false] call life_fnc_policeLogs;";
            x = PM_X(0.3535);
            y = PM_Y(0.28);
            w = 0.418 * safezoneW;
            h = 0.3 * safezoneH;
        };
        class LogsInfoBg: Life_RscText {
            idc = 9993;
            text = "";
            colorBackground[] = {0,0,0,0.4};
            x = PM_X(0.3535);
            y = PM_Y(0.585);
            w = 0.418 * safezoneW;
            h = 0.143 * safezoneH;
        };
        class LogsInfoGroup: Life_RscControlsGroup {
            idc = 9994;
            x = PM_X(0.3535);
            y = PM_Y(0.585);
            w = 0.418 * safezoneW;
            h = 0.143 * safezoneH;

            class Controls {
                class LogsInfo: Life_RscStructuredText {
                    idc = 9995;
                    text = "";
                    x = 0;
                    y = 0;
                    w = 0.4 * safezoneW;
                    h = 0.14 * safezoneH;
                };
            };
        };
        class LogsRefresh: Life_RscButtonMenu {
            idc = 9996;
            text = "$STR_Admin_LogsRefresh";
            colorBackground[] = PM_THEME_BG;
            onButtonClick = "[""refresh"",false] call life_fnc_policeLogs;";
            x = PM_X(0.3535);
            y = PM_Y(0.735);
            w = 0.418 * safezoneW;
            h = 0.03 * safezoneH;
        };

        //Shown only while one of those is open (fn_policeSetPanel.sqf)
        class PanelClose: Life_RscButtonMenu {
            idc = 9977;
            text = "$STR_Global_CloseMenu";
            tooltip = "$STR_Police_PanelClose_Tip";
            colorBackground[] = PM_THEME_BG;
            onButtonClick = "[""overview""] call life_fnc_policePlaceholder;";
            x = PM_X(0.3535);
            y = PM_Y(0.782);
            w = 0.293 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class ButtonExecute: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Admin_Execute";
            colorBackground[] = PM_THEME_BG;
            onButtonClick = "[""execute""] call life_fnc_policeMenu;";
            x = PM_X(0.2285);
            y = PM_Y(0.782);
            w = 0.12 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class ButtonClose: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = PM_X(0.6515);
            y = PM_Y(0.782);
            w = 0.12 * safezoneW;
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
            x = PM_X(0.765);
            y = PM_Y(0.19);
            w = 0.014 * safezoneW;
            h = 0.022 * safezoneH;
        };
    };
};
