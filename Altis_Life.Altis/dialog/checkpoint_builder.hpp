/*
    File: checkpoint_builder.hpp

    Police Checkpoint Builder (core\checkpoint\fn_cpBuilder.sqf): a panel on
    the left (items, info, controls, Ground Snap, Exit); the rest of the screen
    is the 3D view from the builder camera. Esc closes it.
    The script keeps the panel's area in CPB_PANEL (fn_cpBuilder.sqf) so clicks
    on it don't place items: keep them the same if this moves.
*/
#define CPB_X(N) (N * safezoneW + safezoneX)
#define CPB_Y(N) (N * safezoneH + safezoneY)
#define CPB_THEME {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.8}

class Life_CheckpointBuilder {
    idd = 9600;
    movingEnable = 0;
    enableSimulation = 1;
    onUnload = "[""close""] call life_fnc_cpBuilder;";

    class controlsBackground {
        class CpbTitleBG: Life_RscText {
            idc = -1;
            colorBackground[] = CPB_THEME;
            x = CPB_X(0.01);
            y = CPB_Y(0.2);
            w = 0.17 * safezoneW;
            h = 0.03 * safezoneH;
        };
        class CpbBG: Life_RscText {
            idc = -1;
            colorBackground[] = {0,0,0,0.7};
            x = CPB_X(0.01);
            y = CPB_Y(0.23);
            w = 0.17 * safezoneW;
            h = 0.62 * safezoneH;
        };
        class CpbTitle: Life_RscText {
            idc = -1;
            text = "$STR_CP_Command";
            colorBackground[] = {0,0,0,0};
            x = CPB_X(0.01);
            y = CPB_Y(0.2);
            w = 0.17 * safezoneW;
            h = 0.03 * safezoneH;
        };
    };

    class controls {
        //Items: "Name - $price" (data: class in Config_Checkpoints.hpp Items)
        class CpbItems: Life_RscListBox {
            idc = 9601;
            sizeEx = 0.032;
            onLBSelChanged = "[""select""] call life_fnc_cpBuilder;";
            x = CPB_X(0.015);
            y = CPB_Y(0.235);
            w = 0.16 * safezoneW;
            h = 0.32 * safezoneH;
        };
        //Selected item, placed X / max, bank, snap, can place / why not
        class CpbInfo: Life_RscStructuredText {
            idc = 9602;
            x = CPB_X(0.015);
            y = CPB_Y(0.56);
            w = 0.16 * safezoneW;
            h = 0.13 * safezoneH;
        };
        //Controls help
        class CpbHelp: Life_RscStructuredText {
            idc = 9603;
            text = "$STR_CP_Help";
            x = CPB_X(0.015);
            y = CPB_Y(0.69);
            w = 0.16 * safezoneW;
            h = 0.12 * safezoneH;
        };
        class CpbSnap: Life_RscButtonMenu {
            idc = 9604;
            text = "";
            colorBackground[] = {0.2,0.2,0.2,0.8};
            onButtonClick = "[""snap""] call life_fnc_cpBuilder;";
            x = CPB_X(0.015);
            y = CPB_Y(0.815);
            w = 0.0775 * safezoneW;
            h = 0.028 * safezoneH;
        };
        class CpbExit: Life_RscButtonMenu {
            idc = 9605;
            text = "$STR_CP_Exit";
            colorBackground[] = {0.6,0.15,0.15,0.8};
            onButtonClick = "closeDialog 0;";
            x = CPB_X(0.0975);
            y = CPB_Y(0.815);
            w = 0.0775 * safezoneW;
            h = 0.028 * safezoneH;
        };
    };
};
