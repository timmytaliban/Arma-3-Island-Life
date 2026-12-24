// Trunk / storage menu (vehicles, house storage boxes, House Placeables). Centred.
// Three columns: the storage, your inventory, and Item Info (fn_itemInfo.sqf, idc 2026 / 2027)
#define TRUNK_X (-0.05)
#define TRUNK_W 1.1

class TrunkMenu {
    idd = 3500;
    name = "TrunkMenu";
    movingEnable = 0;
    enableSimulation = 1;

    class controlsBackground {
        class RscTitleBackground: Life_RscText {
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            idc = -1;
            x = TRUNK_X;
            y = 0.2;
            w = TRUNK_W;
            h = (1 / 25);
        };

        class RscBackground: Life_RscText {
            colorBackground[] = {0, 0, 0, 0.7};
            idc = -1;
            x = TRUNK_X;
            y = 0.2 + (11 / 250);
            w = TRUNK_W;
            h = 0.7 - (22 / 250);
        };

        class RscTitleText: Life_RscTitle {
            colorBackground[] = {0, 0, 0, 0};
            idc = 3501;
            text = "";
            x = TRUNK_X;
            y = 0.2;
            w = TRUNK_W;
            h = (1 / 25);
        };

        class VehicleWeight : RscTitleText {
            idc = 3504;
            style = 1;
            text = "";
        };

        class RscTrunkText: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_Trunk_TInventory";
            sizeEx = 0.04;
            x = TRUNK_X + 0.01;
            y = 0.25;
            w = 0.36;
            h = 0.04;
        };

        class RscPlayerText: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_Trunk_PInventory";
            sizeEx = 0.04;
            x = TRUNK_X + 0.38;
            y = 0.25;
            w = 0.36;
            h = 0.04;
        };

        class RscItemInfoText: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_PM_ItemInfo";
            sizeEx = 0.04;
            x = TRUNK_X + 0.75;
            y = 0.25;
            w = 0.34;
            h = 0.04;
        };

        class RscItemInfoBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {0, 0, 0, 0.4};
            text = "";
            x = TRUNK_X + 0.75;
            y = 0.29;
            w = 0.34;
            h = 0.42;
        };
    };

    class Controls {
        class TrunkGear: Life_RscListBox {
            idc = 3502;
            text = "";
            sizeEx = 0.030;
            x = TRUNK_X + 0.01;
            y = 0.29;
            w = 0.36;
            h = 0.42;
            onLBSelChanged = "_this call life_fnc_itemInfo;";
        };

        class PlayerGear: Life_RscListBox {
            idc = 3503;
            text = "";
            sizeEx = 0.030;

            x = TRUNK_X + 0.38;
            y = 0.29;
            w = 0.36;
            h = 0.42;
            onLBSelChanged = "_this call life_fnc_itemInfo;";
        };

        // Scrollable so long descriptions don't get cut off. Filled by fn_itemInfo.sqf
        class ItemInfoGroup: Life_RscControlsGroup {
            idc = 2027;
            x = TRUNK_X + 0.75;
            y = 0.29;
            w = 0.34;
            h = 0.42;

            class Controls {
                class ItemInfoText: Life_RscStructuredText {
                    idc = 2026;
                    text = "";
                    x = 0.005;
                    y = 0.005;
                    w = 0.31;
                    h = 0.41;
                };
            };
        };

        class TrunkEdit: Life_RscEdit {
            idc = 3505;
            text = "1";
            sizeEx = 0.030;
            x = TRUNK_X + 0.01;
            y = 0.72;
            w = 0.36;
            h = 0.03;
        };

        class PlayerEdit: Life_RscEdit {
            idc = 3506;
            text = "1";
            sizeEx = 0.030;
            x = TRUNK_X + 0.38;
            y = 0.72;
            w = 0.36;
            h = 0.03;
        };

        class TakeItem: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Trunk_Take";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[] call life_fnc_vehTakeItem;";
            x = TRUNK_X + 0.19 - (3.125 / 40);
            y = 0.78;
            w = (6.25 / 40);
            h = (1 / 25);
        };

        class StoreItem: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Trunk_Store";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[] call life_fnc_vehStoreItem;";
            x = TRUNK_X + 0.56 - (3.125 / 40);
            y = 0.78;
            w = (6.25 / 40);
            h = (1 / 25);
        };

        class ButtonClose: Life_RscButtonMenu {
            idc = -1;
            //shortcuts[] = {0x00050000 + 2};
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = TRUNK_X;
            y = 0.9 - (1 / 25);
            w = (6.25 / 40);
            h = (1 / 25);
        };
    };
};