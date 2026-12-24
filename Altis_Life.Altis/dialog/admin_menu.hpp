/*
    The Admin Menu, for every admin level (commands and panels are limited by level). Opened from
    the Y menu's Admin Menu button, Y on the death screen, or Y while restrained / tazed.
    (It used to be the Super Admin Menu; the old admin menu, admin_menu.hpp, isn't opened any more.)
        Left   - Command list (3101), fn_adminCommandList.sqf. Double-click or Execute to run.
        Centre - Selected player's saved record, every side (3103), fn_adminPlayerInfo.sqf.
                 Works for online and offline players (read from the database).
        Right  - Player list (3102): Online (in the server now) or All (everyone in the
                 database), with a search box. fn_adminPlayerList.sqf.
*/
#define SA_COLOUR "(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])"

class life_admin_menu {
    idd = 3100;
    name = "life_admin_menu";
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "[] spawn life_fnc_adminMenu;";

    class controlsBackground {
        class MainBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {0,0,0,0.7};
            x = 0.15 * safezoneW + safezoneX;
            y = 0.12 * safezoneH + safezoneY;
            w = 0.7 * safezoneW;
            h = 0.76 * safezoneH;
        };

        class TitleBar: Life_RscText {
            idc = -1;
            colorBackground[] = {SA_COLOUR, "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            text = "";
            x = 0.15 * safezoneW + safezoneX;
            y = 0.098 * safezoneH + safezoneY;
            w = 0.7 * safezoneW;
            h = 0.022 * safezoneH;
        };

        //Title text, left end of the title bar
        class TitleText: Life_RscText {
            idc = -1;
            text = "$STR_SA_Title";
            x = 0.15 * safezoneW + safezoneX;
            y = 0.098 * safezoneH + safezoneY;
            w = 0.09 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class CommandsHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {SA_COLOUR, 0.5};
            text = "$STR_Admin_Commands";
            x = 0.158 * safezoneW + safezoneX;
            y = 0.128 * safezoneH + safezoneY;
            w = 0.15 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class InfoHeader: Life_RscText {
            idc = 3109;
            colorBackground[] = {SA_COLOUR, 0.5};
            text = "$STR_Admin_PlayerInfo";
            x = 0.316 * safezoneW + safezoneX;
            y = 0.128 * safezoneH + safezoneY;
            w = 0.368 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class PlayersHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {SA_COLOUR, 0.5};
            text = "$STR_Admin_Players";
            x = 0.692 * safezoneW + safezoneX;
            y = 0.128 * safezoneH + safezoneY;
            w = 0.15 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class InfoBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {0,0,0,0.5};
            x = 0.316 * safezoneW + safezoneX;
            y = 0.153 * safezoneH + safezoneY;
            w = 0.368 * safezoneW;
            h = 0.68 * safezoneH;
        };
    };

    class controls {
        //Left: commands
        class CommandList_SA: Life_RscListBox {
            idc = 3101;
            text = "";
            sizeEx = 0.035;
            onLBDblClick = "[] call life_fnc_adminExecute;";
            x = 0.158 * safezoneW + safezoneX;
            y = 0.153 * safezoneH + safezoneY;
            w = 0.15 * safezoneW;
            h = 0.68 * safezoneH;
        };

        //Centre title bar: side dropdown on the right (Civilian / BLUFOR / INDEP). Used by every centre panel
        class Side_SA: Life_RscCombo {
            idc = 3110;
            sizeEx = 0.028;
            onLBSelChanged = "[""side""] call life_fnc_adminMenuPanel;";
            x = 0.614 * safezoneW + safezoneX;
            y = 0.128 * safezoneH + safezoneY;
            w = 0.07 * safezoneW;
            h = 0.022 * safezoneH;
        };

        //Coloured circle left of the side dropdown: blue BLUFOR, green INDEP, purple Civilian (fn_adminMenuPanel.sqf)
        class SideDot_SA: Life_RscPictureKeepAspect {
            idc = 3116;
            text = "\A3\ui_f\data\map\markers\military\dot_CA.paa";
            colorText[] = {0.7,0.3,0.9,1};
            x = 0.614 * safezoneW + safezoneX - 0.019 * safezoneH;
            y = 0.1295 * safezoneH + safezoneY;
            w = 0.019 * safezoneH * 0.75;
            h = 0.019 * safezoneH;
        };

        //Centre (Player Information): Name / Steam ID in read-only boxes (select + Ctrl+C to copy), then the record
        class NameLabel_SA: Life_RscText {
            idc = 3111;
            text = "$STR_Admin_InfoName";
            colorText[] = {0.71,0.71,0.71,1};
            sizeEx = 0.03;
            x = 0.319 * safezoneW + safezoneX;
            y = 0.157 * safezoneH + safezoneY;
            w = 0.05 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class Name_SA: Life_RscEdit {
            idc = 3112;
            text = "";
            canModify = 0;
            sizeEx = 0.03;
            colorBackground[] = {0,0,0,0.5};
            x = 0.37 * safezoneW + safezoneX;
            y = 0.157 * safezoneH + safezoneY;
            w = 0.31 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class UIDLabel_SA: NameLabel_SA {
            idc = 3113;
            text = "$STR_Admin_InfoUID";
            y = 0.19 * safezoneH + safezoneY;
        };

        class UID_SA: Name_SA {
            idc = 3114;
            y = 0.19 * safezoneH + safezoneY;
        };

        //Steam name: only known while they're online (their game sends it, fn_adminPlayerInfo.sqf)
        class SteamLabel_SA: NameLabel_SA {
            idc = 3117;
            text = "$STR_SA_SteamName";
            y = 0.223 * safezoneH + safezoneY;
        };

        class Steam_SA: Name_SA {
            idc = 3118;
            y = 0.223 * safezoneH + safezoneY;
        };

        //The record (scrolls; fn_adminPlayerInfo.sqf grows the text to fit)
        class InfoGroup_SA: Life_RscControlsGroup {
            idc = 3104;
            x = 0.316 * safezoneW + safezoneX;
            y = 0.259 * safezoneH + safezoneY;
            w = 0.368 * safezoneW;
            h = 0.574 * safezoneH;

            class Controls {
                class Info_SA: Life_RscStructuredText {
                    idc = 3103;
                    text = "";
                    x = 0.004 * safezoneW;
                    y = 0.002 * safezoneH;
                    w = 0.35 * safezoneW;
                    h = 0.6 * safezoneH;
                };
            };
        };

        //Centre status line for the side-based panels (License Menu, Manage Virtual Items, Manage Vehicles,
        //Virtual Item Spawner): LIVE (green) or OFFLINE (red) + the side being edited (fn_adminStatus.sqf)
        class Status_SA: Life_RscStructuredText {
            idc = 3170;
            text = "";
            colorBackground[] = {0,0,0,0.4};
            x = 0.316 * safezoneW + safezoneX;
            y = 0.157 * safezoneH + safezoneY;
            w = 0.368 * safezoneW;
            h = 0.03 * safezoneH;
        };

        //Centre (License Menu): the selected player's licenses for the side picked, Give / Remove (fn_adminLicenses.sqf)
        class LicenseList_SA: Life_RscListBox {
            idc = 3120;
            text = "";
            sizeEx = 0.033;
            x = 0.316 * safezoneW + safezoneX;
            y = 0.192 * safezoneH + safezoneY;
            w = 0.368 * safezoneW;
            h = 0.565 * safezoneH;
        };

        class LicenseGive_SA: Life_RscButtonMenu {
            idc = 3121;
            text = "$STR_Admin_LicenseGive";
            colorBackground[] = {SA_COLOUR, 0.5};
            onButtonClick = "[""give""] call life_fnc_adminLicenses;";
            x = 0.316 * safezoneW + safezoneX;
            y = 0.768 * safezoneH + safezoneY;
            w = 0.181 * safezoneW;
            h = 0.028 * safezoneH;
        };

        class LicenseRemove_SA: LicenseGive_SA {
            idc = 3122;
            text = "$STR_Admin_LicenseRemove";
            onButtonClick = "[""remove""] call life_fnc_adminLicenses;";
            x = 0.503 * safezoneW + safezoneX;
        };

        class LicenseBack_SA: LicenseGive_SA {
            idc = 3123;
            text = "$STR_SA_Back";
            onButtonClick = "[""info""] call life_fnc_adminMenuPanel;";
            y = 0.802 * safezoneH + safezoneY;
            w = 0.368 * safezoneW;
        };

        //Centre (Manage Virtual Items): the selected player's items for the side picked, tick (double-click),
        //quantity, justification, Remove (fn_adminPlayerItems.sqf)
        class ItemsList_SA: LicenseList_SA {
            idc = 3130;
            onLBDblClick = "[""tick""] call life_fnc_adminPlayerItems;";
            h = 0.465 * safezoneH;
        };

        class ItemsAmount_SA: Life_RscEdit {
            idc = 3131;
            text = "1";
            tooltip = "$STR_Admin_PItemsAmount_Tip";
            x = 0.316 * safezoneW + safezoneX;
            y = 0.664 * safezoneH + safezoneY;
            w = 0.368 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class ItemsJustifyLabel_SA: Life_RscText {
            idc = 3132;
            text = "$STR_Police_RvJustification";
            colorText[] = {0.71,0.71,0.71,1};
            sizeEx = 0.03;
            x = 0.316 * safezoneW + safezoneX;
            y = 0.698 * safezoneH + safezoneY;
            w = 0.368 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class ItemsJustify_SA: ItemsAmount_SA {
            idc = 3133;
            text = "";
            maxChars = 100;
            tooltip = "$STR_Admin_PItemsJustify_Tip";
            y = 0.722 * safezoneH + safezoneY;
        };

        class ItemsRemove_SA: LicenseBack_SA {
            idc = 3134;
            text = "$STR_Admin_PItemsRemove";
            onButtonClick = "[""remove""] call life_fnc_adminPlayerItems;";
            y = 0.768 * safezoneH + safezoneY;
        };

        class ItemsBack_SA: LicenseBack_SA {
            idc = 3135;
        };

        //Centre (Set Cop / Indep Level, Set Bank / Cash Money, Blacklist): current value, new value, Set (fn_adminEdit.sqf).
        //Only the controls for the command that's open are shown
        class EditInfo_SA: Life_RscStructuredText {
            idc = 3150;
            text = "";
            colorBackground[] = {0,0,0,0.4};
            x = 0.316 * safezoneW + safezoneX;
            y = 0.157 * safezoneH + safezoneY;
            w = 0.368 * safezoneW;
            h = 0.12 * safezoneH;
        };

        class EditLevel_SA: Life_RscCombo {
            idc = 3151;
            x = 0.316 * safezoneW + safezoneX;
            y = 0.285 * safezoneH + safezoneY;
            w = 0.368 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class EditAmount_SA: Life_RscEdit {
            idc = 3152;
            text = "";
            tooltip = "$STR_Admin_MoneyAmount_Tip";
            x = 0.316 * safezoneW + safezoneX;
            y = 0.285 * safezoneH + safezoneY;
            w = 0.368 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class EditSet_SA: LicenseBack_SA {
            idc = 3153;
            text = "$STR_Admin_Set";
            onButtonClick = "[""set""] call life_fnc_adminEdit;";
            y = 0.325 * safezoneH + safezoneY;
        };

        //Set Bank / Cash Money: Add Money next to Set (Set is made half width for those: fn_adminEdit.sqf)
        class EditAdd_SA: LicenseRemove_SA {
            idc = 3157;
            text = "$STR_SA_AddMoney";
            tooltip = "$STR_SA_AddMoney_Tip";
            onButtonClick = "[""add""] call life_fnc_adminEdit;";
            x = 0.44 * safezoneW + safezoneX;
            y = 0.325 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
        };

        class EditRemove_SA: EditAdd_SA {
            idc = 3158;
            text = "$STR_SA_RemoveMoney";
            tooltip = "$STR_SA_RemoveMoney_Tip";
            onButtonClick = "[""remove""] call life_fnc_adminEdit;";
            x = 0.564 * safezoneW + safezoneX;
        };

        class EditBlacklist_SA: LicenseGive_SA {
            idc = 3156;
            text = "$STR_Admin_BlacklistSet";
            onButtonClick = "[""blacklistOn""] call life_fnc_adminEdit;";
            y = 0.285 * safezoneH + safezoneY;
        };

        class EditUnblacklist_SA: LicenseRemove_SA {
            idc = 3154;
            text = "$STR_Admin_BlacklistRemove";
            onButtonClick = "[""blacklistOff""] call life_fnc_adminEdit;";
            y = 0.285 * safezoneH + safezoneY;
        };

        class EditBack_SA: LicenseBack_SA {
            idc = 3155;
        };

        //Centre (Manage Vehicles): the selected player's vehicles for the side picked, tick (double-click),
        //Repair / Refuel / Delete (fn_adminVehicles.sqf)
        class VehList_SA: LicenseList_SA {
            idc = 3160;
            sizeEx = 0.03;
            onLBDblClick = "[""tick""] call life_fnc_adminVehicles;";
            h = 0.53 * safezoneH;
        };

        class VehRepair_SA: LicenseGive_SA {
            idc = 3161;
            text = "$STR_SA_VehRepair";
            onButtonClick = "[""repair""] call life_fnc_adminVehicles;";
            y = 0.729 * safezoneH + safezoneY;
        };

        class VehRefuel_SA: LicenseRemove_SA {
            idc = 3162;
            text = "$STR_SA_VehRefuel";
            onButtonClick = "[""refuel""] call life_fnc_adminVehicles;";
            y = 0.729 * safezoneH + safezoneY;
        };

        class VehRemoveItems_SA: LicenseGive_SA {
            idc = 3165;
            text = "$STR_SA_VehRemoveItems";
            tooltip = "$STR_SA_VehRemoveItems_Tip";
            onButtonClick = "[""removeItems""] call life_fnc_adminVehicles;";
            y = 0.765 * safezoneH + safezoneY;
        };

        class VehDelete_SA: LicenseRemove_SA {
            idc = 3163;
            text = "$STR_SA_VehDelete";
            colorBackground[] = {0.7,0.15,0.15,0.6};
            onButtonClick = "[""delete""] spawn life_fnc_adminVehicles;";
            y = 0.765 * safezoneH + safezoneY;
        };

        class VehBack_SA: LicenseBack_SA {
            idc = 3164;
        };

        //Centre (Manage Houses, fn_adminHouses.sqf). Houses view: house list + Info.
        //Info view: Virtual Items / Arma Gear button, boxes and items (tick: double-click), amount, Remove Items, Back to Houses.
        //fn_adminHouses.sqf shows the controls for the view and moves the list
        class HouseShow_SA: LicenseBack_SA {
            idc = 3184;
            text = "$STR_SA_HouseShowVirtual";
            tooltip = "$STR_SA_HouseShow_Tip";
            onButtonClick = "[""show""] call life_fnc_adminHouses;";
            y = 0.157 * safezoneH + safezoneY;
        };

        class HouseList_SA: LicenseList_SA {
            idc = 3180;
            sizeEx = 0.03;
            onLBDblClick = "[""tick""] call life_fnc_adminHouses;";
            onLBSelChanged = "[""select""] call life_fnc_adminHouses;";
            y = 0.157 * safezoneH + safezoneY;
            h = 0.6 * safezoneH;
        };

        class HouseAmount_SA: ItemsAmount_SA {
            idc = 3185;
            tooltip = "$STR_SA_HouseAmount_Tip";
            y = 0.662 * safezoneH + safezoneY;
        };

        class HouseRemove_SA: LicenseBack_SA {
            idc = 3186;
            text = "$STR_SA_HouseRemove";
            colorBackground[] = {0.7,0.15,0.15,0.6};
            onButtonClick = "[""remove""] call life_fnc_adminHouses;";
            y = 0.699 * safezoneH + safezoneY;
        };

        class HouseInfo_SA: LicenseBack_SA {
            idc = 3182;
            text = "$STR_SA_HouseInfo";
            onButtonClick = "[""info""] call life_fnc_adminHouses;";
            y = 0.765 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
        };

        class HouseBackList_SA: HouseInfo_SA {
            idc = 3183;
            text = "$STR_SA_HouseBackList";
            onButtonClick = "[""back""] call life_fnc_adminHouses;";
            w = 0.368 * safezoneW;
        };

        //Houses view: Force Sale / Delete the selected house (both ask to confirm), next to Info
        class HouseSell_SA: HouseInfo_SA {
            idc = 3188;
            text = "$STR_SA_HouseForceSale";
            tooltip = "$STR_SA_HouseForceSale_Tip";
            onButtonClick = "[""sell""] spawn life_fnc_adminHouses;";
            x = 0.44 * safezoneW + safezoneX;
        };

        class HouseDelete_SA: HouseInfo_SA {
            idc = 3189;
            text = "$STR_SA_HouseDelete";
            tooltip = "$STR_SA_HouseDelete_Tip";
            colorBackground[] = {0.7,0.15,0.15,0.6};
            onButtonClick = "[""delete""] spawn life_fnc_adminHouses;";
            x = 0.564 * safezoneW + safezoneX;
        };

        //Houses view: map under the list, centred on the selected house (red dot)
        class HouseMap_SA: Life_RscMapControl {
            idc = 3187;
            x = 0.316 * safezoneW + safezoneX;
            y = 0.462 * safezoneH + safezoneY;
            w = 0.368 * safezoneW;
            h = 0.297 * safezoneH;
            maxSatelliteAlpha = 0.75;
            alphaFadeStartScale = 1.15;
            alphaFadeEndScale = 1.29;
            onDraw = "if !(life_sa_houseMapPos isEqualTo []) then {(_this select 0) drawIcon ['\A3\ui_f\data\map\markers\military\dot_CA.paa',[0.9,0.1,0.1,1],life_sa_houseMapPos,22,22,0,'',0];};";
        };

        class HouseBack_SA: LicenseBack_SA {
            idc = 3181;
        };

        //Centre (Manage Gangs): gangs and members, Kick / Promote / Force Disband (fn_adminGangs.sqf)
        class GangList_SA: LicenseList_SA {
            idc = 3190;
            sizeEx = 0.03;
            y = 0.157 * safezoneH + safezoneY;
            h = 0.565 * safezoneH;
        };

        class GangKick_SA: LicenseGive_SA {
            idc = 3191;
            text = "$STR_SA_GangKick";
            onButtonClick = "[""kick""] spawn life_fnc_adminGangs;";
            y = 0.729 * safezoneH + safezoneY;
        };

        class GangPromote_SA: LicenseRemove_SA {
            idc = 3192;
            text = "$STR_SA_GangPromote";
            onButtonClick = "[""promote""] spawn life_fnc_adminGangs;";
            y = 0.729 * safezoneH + safezoneY;
        };

        class GangDisband_SA: LicenseBack_SA {
            idc = 3193;
            text = "$STR_SA_GangDisband";
            colorBackground[] = {0.7,0.15,0.15,0.6};
            onButtonClick = "[""disband""] spawn life_fnc_adminGangs;";
            y = 0.765 * safezoneH + safezoneY;
        };

        class GangBack_SA: LicenseBack_SA {
            idc = 3194;
        };

        //Centre (Virtual Item Spawner): every virtual item, quantity, Spawn (on the ground by you) /
        //Give (to the selected player, side picked) (fn_adminSpawner.sqf)
        class SpawnList_SA: LicenseList_SA {
            idc = 3140;
            h = 0.53 * safezoneH;
        };

        class SpawnAmount_SA: ItemsAmount_SA {
            idc = 3141;
            tooltip = "$STR_Admin_VItemsAmount_Tip";
            y = 0.729 * safezoneH + safezoneY;
        };

        class SpawnSpawn_SA: LicenseGive_SA {
            idc = 3142;
            text = "$STR_Admin_VItemsSpawn";
            tooltip = "$STR_Admin_VItemsSpawn_Tip";
            onButtonClick = "[""spawn""] call life_fnc_adminSpawner;";
        };

        class SpawnGive_SA: LicenseRemove_SA {
            idc = 3143;
            text = "$STR_Admin_VItemsGive";
            tooltip = "$STR_SA_SpawnGive_Tip";
            onButtonClick = "[""give""] call life_fnc_adminSpawner;";
        };

        class SpawnBack_SA: LicenseBack_SA {
            idc = 3144;
        };

        //Search box on the title bar, left of the side dropdown: filters the list as you type
        class SpawnSearch_SA: Life_RscEdit {
            idc = 3145;
            text = "";
            tooltip = "$STR_Admin_VItemsSearch_Tip";
            onKeyUp = "[""filter""] call life_fnc_adminSpawner;";
            x = 0.522 * safezoneW + safezoneX;
            y = 0.1285 * safezoneH + safezoneY;
            w = 0.088 * safezoneW;
            h = 0.021 * safezoneH;
        };

        //Right: Online / All, search, player list
        class OnlineButton_SA: Life_RscButtonMenu {
            idc = 3105;
            text = "$STR_SA_Online";
            colorBackground[] = {SA_COLOUR, 0.5};
            onButtonClick = "[""online""] call life_fnc_adminPlayerList;";
            x = 0.692 * safezoneW + safezoneX;
            y = 0.153 * safezoneH + safezoneY;
            w = 0.0735 * safezoneW;
            h = 0.025 * safezoneH;
        };

        class AllButton_SA: OnlineButton_SA {
            idc = 3106;
            text = "$STR_SA_All";
            onButtonClick = "[""all""] call life_fnc_adminPlayerList;";
            x = 0.7685 * safezoneW + safezoneX;
        };

        class Search_SA: Life_RscEdit {
            idc = 3107;
            text = "";
            tooltip = "$STR_SA_Search_Tip";
            onKeyUp = "[""fill""] call life_fnc_adminPlayerList;";
            x = 0.692 * safezoneW + safezoneX;
            y = 0.182 * safezoneH + safezoneY;
            w = 0.098 * safezoneW;
            h = 0.028 * safezoneH;
        };

        //Name / Steam ID: what the list shows and what the search box searches (fn_adminPlayerList.sqf)
        class SearchBy_SA: OnlineButton_SA {
            idc = 3115;
            text = "$STR_SA_ByName";
            tooltip = "$STR_SA_SearchBy_Tip";
            onButtonClick = "[""searchby""] call life_fnc_adminPlayerList;";
            x = 0.792 * safezoneW + safezoneX;
            y = 0.182 * safezoneH + safezoneY;
            w = 0.05 * safezoneW;
            h = 0.028 * safezoneH;
        };

        class Count_SA: Life_RscText {
            idc = 3108;
            text = "";
            colorText[] = {0.71,0.71,0.71,1};
            sizeEx = 0.028;
            x = 0.692 * safezoneW + safezoneX;
            y = 0.212 * safezoneH + safezoneY;
            w = 0.15 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class PlayerList_SA: Life_RscListBox {
            idc = 3102;
            text = "";
            sizeEx = 0.033;
            onLBSelChanged = "[""select""] call life_fnc_adminPlayerInfo;"; //Also refreshes the License / Items panel if open
            x = 0.692 * safezoneW + safezoneX;
            y = 0.236 * safezoneH + safezoneY;
            w = 0.15 * safezoneW;
            h = 0.597 * safezoneH;
        };

        //Centre: the admin menu's ESP, Comp, Weather / Time, Admin Logs and Jail panels (same scripts, admin_panels.hpp)
        #define AP_LEFT 0.316
        #define AP_WIDTH 0.368
        #define AP_TOP 0.157
        //Comp: keep its "to me" button here (not in the admin menu)
        #define AP_COMP_SELF 1
        #include "admin_panels.hpp"
        #undef AP_LEFT
        #undef AP_WIDTH
        #undef AP_TOP
        #undef AP_COMP_SELF

        //Bottom
        class ButtonExecute_SA: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Admin_Execute";
            colorBackground[] = {SA_COLOUR, 0.5};
            onButtonClick = "[] call life_fnc_adminExecute;";
            x = 0.158 * safezoneW + safezoneX;
            y = 0.843 * safezoneH + safezoneY;
            w = 0.15 * safezoneW;
            h = 0.025 * safezoneH;
        };

        class ButtonClose_SA: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = 0.692 * safezoneW + safezoneX;
            y = 0.843 * safezoneH + safezoneY;
            w = 0.15 * safezoneW;
            h = 0.025 * safezoneH;
        };

        //Title bar, left of the X: reload this menu (fn_adminReload.sqf)
        class ButtonRefresh_SA: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Admin_Refresh";
            tooltip = "$STR_Admin_Refresh_Tip";
            colorBackground[] = {0,0,0,0.5};
            onButtonClick = "[] spawn life_fnc_adminReload;";
            sizeEx = 0.03;
            x = 0.785 * safezoneW + safezoneX;
            y = 0.098 * safezoneH + safezoneY;
            w = 0.05 * safezoneW;
            h = 0.022 * safezoneH;
        };

        //Small "X" in the top right corner of the title bar
        class ButtonCloseX_SA: Life_RscButton {
            idc = -1;
            type = 1; //CT_BUTTON (Life_RscButton doesn't set a type)
            text = "X";
            tooltip = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            colorBackground[] = {0,0,0,0};
            colorBackgroundActive[] = {0.8,0.15,0.15,0.8};
            colorFocused[] = {0,0,0,0};
            offsetX = 0;
            offsetY = 0;
            offsetPressedX = 0;
            offsetPressedY = 0;
            x = 0.836 * safezoneW + safezoneX;
            y = 0.098 * safezoneH + safezoneY;
            w = 0.014 * safezoneW;
            h = 0.022 * safezoneH;
        };
    };
};
