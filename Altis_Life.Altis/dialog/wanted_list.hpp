/*
    Wanted Menu (police, and admins through fn_adminWanted.sqf).

    Layout:
        Left   - Player list (2401). Toggle at the top between Online Players
                 and Wanted Players (fn_wantedSwitch.sqf). Selecting someone
                 loads their charges (fn_wantedGrab.sqf).
        Centre - The selected player's charges (2402), one row per crime type
                 (fn_wantedInfo.sqf), and their bounty (2403).
                 Pardon Charge removes ONE of the selected charge,
                 Pardon All clears every charge (fn_pardon.sqf).
        Right  - Every crime (2407). Select one and press Add Charge (fn_wantedAddP.sqf).
*/
#define WL_THEME_BG {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5}

class life_wanted_menu {
    idd = 2400;
    name= "life_wanted_menu";
    movingEnable = false;
    enableSimulation = true;
    onUnload = "life_admin_wantedMode = false;"; //Ends admin mode (fn_adminWanted.sqf)

    class controlsBackground {
        class Life_RscTitleBackground: Life_RscText {
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            idc = -1;
            x = -0.13;
            y = 0.15;
            w = 1.26;
            h = (1 / 25);
        };

        class MainBackground: Life_RscText {
            colorBackground[] = {0, 0, 0, 0.7};
            idc = -1;
            x = -0.13;
            y = 0.19;
            w = 1.26;
            h = 0.61;
        };

        class ChargesHeader: Life_RscText {
            idc = -1;
            colorBackground[] = WL_THEME_BG;
            text = "$STR_Wanted_Charges";
            x = 0.175;
            y = 0.2;
            w = 0.4125;
            h = 0.035;
        };

        class CrimesHeader: ChargesHeader {
            text = "$STR_Wanted_Crimes";
            x = 0.5975;
            w = 0.5175;
        };
    };

    class controls {
        class Title: Life_RscTitle {
            colorBackground[] = {0, 0, 0, 0};
            idc = -1;
            text = "$STR_Wanted_Title";
            x = -0.13;
            y = 0.15;
            w = 1.26;
            h = (1 / 25);
        };

        class WantedConnection: Title {
            idc = 2404;
            style = 1;
            text = "";
        };

        //Left: Online Players / Wanted Players toggle
        class ButtonOnline: Life_RscButtonMenu {
            idc = 2408;
            text = "$STR_Wanted_OnlinePlayers";
            colorBackground[] = WL_THEME_BG;
            onButtonClick = "[""online""] call life_fnc_wantedSwitch;";
            x = -0.115;
            y = 0.2;
            w = 0.1375;
            h = 0.035;
        };

        class ButtonWanted: ButtonOnline {
            idc = 2409;
            text = "$STR_Wanted_WantedPlayers";
            onButtonClick = "[""wanted""] call life_fnc_wantedSwitch;";
            x = 0.0275;
        };

        class WantedList: Life_RscListBox {
            idc = 2401;
            text = "";
            sizeEx = 0.035;
            onLBSelChanged = "[] spawn life_fnc_wantedGrab";
            x = -0.115;
            y = 0.245;
            w = 0.28;
            h = 0.54;
        };

        //Centre: the selected player's charges
        class WantedDetails: Life_RscListBox {
            idc = 2402;
            text = "";
            sizeEx = 0.035;
            x = 0.175;
            y = 0.245;
            w = 0.4125;
            h = 0.44;
        };

        class BountyPrice: Life_RscText {
            idc = 2403;
            text = "";
            x = 0.175;
            y = 0.69;
            w = 0.4125;
            h = 0.035;
        };

        class PardonChargeButton: Life_RscButtonMenu {
            idc = 2405;
            text = "$STR_Wanted_PardonCharge";
            tooltip = "$STR_Wanted_PardonCharge_Tip";
            colorBackground[] = WL_THEME_BG;
            onButtonClick = "[""charge""] call life_fnc_pardon;";
            x = 0.175;
            y = 0.75;
            w = 0.20375;
            h = 0.035;
        };

        class PardonAllButton: PardonChargeButton {
            idc = 2410;
            text = "$STR_Wanted_PardonAll";
            tooltip = "$STR_Wanted_PardonAll_Tip";
            onButtonClick = "[""all""] call life_fnc_pardon;";
            x = 0.38375;
        };

        //Right: every crime
        class WantedAddL: Life_RscListBox {
            idc = 2407;
            text = "";
            sizeEx = 0.035;
            x = 0.5975;
            y = 0.245;
            w = 0.5175;
            h = 0.495;
        };

        class ButtonWantedAdd: PardonChargeButton {
            idc = 9800;
            text = "$STR_Wanted_AddCharge";
            tooltip = "$STR_Wanted_AddCharge_Tip";
            onButtonClick = "[] call life_fnc_wantedAddP;";
            x = 0.5975;
            w = 0.5175;
        };

        class CloseButtonKey: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = -0.13;
            y = 0.805;
            w = (6.25 / 40);
            h = (1 / 25);
        };
    };
};
