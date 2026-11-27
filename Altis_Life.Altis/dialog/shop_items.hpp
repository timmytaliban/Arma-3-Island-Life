// Horizontal offset / total width of the shop menu. The menu was widened by 0.3 for the
// Item Info panel and shifted left by half of that so it stays centred on screen.
#define SHOP_OFFSET_X (-0.15)
#define SHOP_WIDTH (0.8 + 0.3)

class shops_menu {
    idd = 2400;
    name= "shops_menu";
    movingEnable = 0;
    enableSimulation = 1;

    class controlsBackground {
        class Life_RscTitleBackground: Life_RscText {
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            idc = -1;
            x = SHOP_OFFSET_X + 0.1;
            y = 0.2;
            w = SHOP_WIDTH;
            h = (1 / 25);
        };

        class MainBackground: Life_RscText {
            colorBackground[] = {0, 0, 0, 0.7};
            idc = -1;
            x = SHOP_OFFSET_X + 0.1;
            y = 0.2 + (11 / 250);
            w = SHOP_WIDTH;
            h = 0.6 - (22 / 250);
        };

        class vasText: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_VS_SI";
            sizeEx = 0.04;
            x = SHOP_OFFSET_X + 0.12;
            y = 0.27;
            w = 0.350;
            h = 0.04;
        };

        class vasgText: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_VS_PI";
            sizeEx = 0.04;
            x = SHOP_OFFSET_X + 0.53;
            y = 0.27;
            w = 0.350;
            h = 0.04;
        };
    };

    class controls {
        class itemList: Life_RscListBox {
            idc = 2401;
            text = "";
            sizeEx = 0.030;
            x = SHOP_OFFSET_X + 0.12;
            y = 0.31;
            w = 0.350;
            h = 0.340;
            onLBSelChanged = "_this call life_fnc_itemInfo;";
        };

        class pItemlist: Life_RscListBox {
            idc = 2402;
            text = "";
            sizeEx = 0.030;
            x = SHOP_OFFSET_X + 0.53;
            y = 0.31;
            w = 0.350;
            h = 0.340;
            onLBSelChanged = "_this call life_fnc_itemInfo;";
        };

        class itemInfoHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_PM_ItemInfo";
            sizeEx = 0.04;
            x = SHOP_OFFSET_X + 0.90;
            y = 0.27;
            w = 0.28;
            h = 0.04;
        };

        class itemInfoBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {0, 0, 0, 0.4};
            text = "";
            x = SHOP_OFFSET_X + 0.90;
            y = 0.31;
            w = 0.28;
            h = 0.34;
        };

        // Scrollable so long descriptions don't get cut off. Filled by fn_itemInfo.sqf
        class itemInfoGroup: Life_RscControlsGroup {
            idc = 2027;
            x = SHOP_OFFSET_X + 0.90;
            y = 0.31;
            w = 0.28;
            h = 0.34;

            class Controls {
                class itemInfoText: Life_RscStructuredText {
                    idc = 2026;
                    text = "";
                    x = 0.005;
                    y = 0.005;
                    w = 0.25;
                    h = 0.33;
                };
            };
        };

        class Title: Life_RscTitle {
            colorBackground[] = {0, 0, 0, 0};
            idc = 2403;
            text = "";
            x = SHOP_OFFSET_X + 0.1;
            y = 0.2;
            w = SHOP_WIDTH;
            h = (1 / 25);
        };

        class PlayersName: Title {
            idc = 601;
            style = 1;
            text = "";
        };

        class buyEdit: Life_RscEdit {
            idc = 2404;
            text = "1";
            sizeEx = 0.030;
            x = SHOP_OFFSET_X + 0.12;
            y = 0.66;
            w = 0.35;
            h = 0.03;
        };

        class sellEdit: Life_RscEdit {
            idc = 2405;
            text = "1";
            sizeEx = 0.030;
            x = SHOP_OFFSET_X + 0.53;
            y = 0.66;
            w = 0.35;
            h = 0.03;
        };

        class ButtonAddG: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_VS_BuyItem";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[] call life_fnc_virt_buy;";
            x = SHOP_OFFSET_X + 0.12 + (0.35 / 2) - ((6.25 / 40) / 2);
            y = 0.70;
            w = (6.25 / 40);
            h = (1 / 25);
        };

        class ButtonRemoveG: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_VS_SellItem";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[] call life_fnc_virt_sell";
            x = SHOP_OFFSET_X + 0.53 + (0.35 / 2) - ((6.25 / 40) / 2);
            y = 0.70;
            w = (6.25 / 40);
            h = (1 / 25);
        };

        class ButtonClose: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = SHOP_OFFSET_X + 0.1;
            y = 0.8 - (1 / 25);
            w = (6.25 / 40);
            h = (1 / 25);
        };
    };
};