/*
    Admin panels shared by the admin menu (admin_menu.hpp) and the Super Admin Menu
    (admin_menu.hpp): ESP, Comp, Weather / Time, Admin Logs, Jail. Same control ids in both,
    so the same scripts drive them (fn_adminDisplay.sqf picks the menu that's open).
    Hidden until their command runs (fn_adminSetPanel.sqf).

    Every class here is a real control (anything inside a dialog's "controls" is created), so
    their bases are outside the dialogs, in admin_panel_bases.hpp. Each control sets its full
    position, relative to the menu's centre column. Before including, define:
        AP_LEFT   left edge of the centre column (fraction of safezoneW)
        AP_WIDTH  its width (fraction of safezoneW)
        AP_TOP    its top (fraction of safezoneH)
    AP_POS(x, y, w, h): x / w = fraction of the column's width, y = offset from its top, h = height (safezoneH).
*/
#define AP_X(F) ((AP_LEFT + (F) * AP_WIDTH) * safezoneW + safezoneX)
#define AP_W(F) ((F) * AP_WIDTH * safezoneW)
#define AP_Y(V) ((AP_TOP + (V)) * safezoneH + safezoneY)
#define AP_H(V) ((V) * safezoneH)
#define AP_POS(XF,YV,WF,HV) x = AP_X(XF); y = AP_Y(YV); w = AP_W(WF); h = AP_H(HV);
#define AP_CLOSE_POS AP_POS(0,0.54,1,0.028)

//--- Comp: give money to yourself or the selected player (fn_adminCompensate.sqf)
class CompInfo_Admin: AP_InfoBoxBase {
    idc = 2940;
    AP_POS(0,0,1,0.1)
};
class CompAmount_Admin: AP_EditBase {
    idc = 2939;
    tooltip = "$STR_Admin_Amount";
    AP_POS(0,0.11,1,0.03)
};
//Justification: in the ADMIN chat message and the admin logs (required below admin level 4)
class CompReasonLabel_Admin: Life_RscText {
    idc = 3040;
    text = "$STR_Admin_CompReason";
    colorText[] = {0.71,0.71,0.71,1};
    sizeEx = 0.03;
    AP_POS(0,0.148,1,0.022)
};
class CompReason_Admin: AP_EditBase {
    idc = 3041;
    maxChars = 150;
    tooltip = "$STR_Admin_CompReason_Tip";
    AP_POS(0,0.172,1,0.03)
};
//Bank (every admin), then Cash and To me (admin level 3+; hidden below that by fn_adminCompensate.sqf)
class CompBank_Admin: AP_ButtonBase {
    idc = 2943;
    text = "$STR_Admin_CompBank";
    tooltip = "$STR_Admin_CompBank_Tip";
    onButtonClick = "[""bank""] spawn life_fnc_adminCompensate;";
    AP_POS(0,0.212,1,0.028)
};
class CompCash_Admin: AP_ButtonBase {
    idc = 2942;
    text = "$STR_Admin_CompCash";
    tooltip = "$STR_Admin_CompCash_Tip";
    onButtonClick = "[""cash""] spawn life_fnc_adminCompensate;";
    AP_POS(0,0.247,1,0.028)
};
//"To me" only where AP_COMP_SELF is defined (the admin menu, admin_menu.hpp)
#ifdef AP_COMP_SELF
class CompSelf_Admin: AP_ButtonBase {
    idc = 2941;
    text = "$STR_Admin_CompSelf";
    tooltip = "$STR_Admin_CompSelf_Tip";
    onButtonClick = "[""self""] spawn life_fnc_adminCompensate;";
    AP_POS(0,0.282,1,0.028)
};
#endif
class CompClose_Admin: AP_CloseBase {
    idc = 2944;
    AP_CLOSE_POS
};

//--- Weather / Time (fn_adminEnvironment.sqf)
class EnvWeatherHeader_Admin: AP_HeaderBase {
    idc = 2945;
    text = "$STR_Admin_Weather";
    AP_POS(0,0,1,0.022)
};
class EnvClear_Admin: AP_ButtonBase {
    idc = 2946;
    text = "$STR_Admin_Weather_Clear";
    onButtonClick = "[""weather"",0] call life_fnc_adminEnvironment;";
    AP_POS(0,0.027,0.4875,0.028)
};
class EnvOvercast_Admin: AP_ButtonBase {
    idc = 2947;
    text = "$STR_Admin_Weather_Overcast";
    onButtonClick = "[""weather"",1] call life_fnc_adminEnvironment;";
    AP_POS(0.5125,0.027,0.4875,0.028)
};
class EnvRain_Admin: AP_ButtonBase {
    idc = 2948;
    text = "$STR_Admin_Weather_Rain";
    onButtonClick = "[""weather"",2] call life_fnc_adminEnvironment;";
    AP_POS(0,0.062,0.4875,0.028)
};
class EnvStorm_Admin: AP_ButtonBase {
    idc = 2949;
    text = "$STR_Admin_Weather_Storm";
    onButtonClick = "[""weather"",3] call life_fnc_adminEnvironment;";
    AP_POS(0.5125,0.062,0.4875,0.028)
};
class EnvFogHeader_Admin: AP_HeaderBase {
    idc = 2954;
    text = "$STR_Admin_Fog";
    AP_POS(0,0.102,1,0.022)
};
class EnvFogSlider_Admin: AP_SliderBase {
    idc = 2955;
    onSliderPosChanged = "[""fogslider"",_this select 1] call life_fnc_adminEnvironment;";
    AP_POS(0,0.129,0.55,0.028)
};
class EnvFogValue_Admin: AP_ValueBase {
    idc = 2956;
    AP_POS(0.56,0.129,0.2,0.028)
};
class EnvFogSet_Admin: AP_SetBase {
    idc = 2957;
    onButtonClick = "[""fog""] call life_fnc_adminEnvironment;";
    AP_POS(0.775,0.129,0.225,0.028)
};
class EnvLightHeader_Admin: AP_HeaderBase {
    idc = 2967;
    text = "$STR_Admin_Lightning";
    AP_POS(0,0.169,1,0.022)
};
class EnvLightSlider_Admin: AP_SliderBase {
    idc = 2968;
    onSliderPosChanged = "[""lightslider"",_this select 1] call life_fnc_adminEnvironment;";
    AP_POS(0,0.196,0.55,0.028)
};
class EnvLightValue_Admin: AP_ValueBase {
    idc = 2969;
    AP_POS(0.56,0.196,0.2,0.028)
};
class EnvLightSet_Admin: AP_SetBase {
    idc = 2970;
    onButtonClick = "[""lightning""] call life_fnc_adminEnvironment;";
    AP_POS(0.775,0.196,0.225,0.028)
};
class EnvWindHeader_Admin: AP_HeaderBase {
    idc = 2971;
    text = "$STR_Admin_Wind";
    AP_POS(0,0.236,1,0.022)
};
class EnvWindSlider_Admin: AP_SliderBase {
    idc = 2972;
    onSliderPosChanged = "[""windslider"",_this select 1] call life_fnc_adminEnvironment;";
    AP_POS(0,0.263,0.55,0.028)
};
class EnvWindValue_Admin: AP_ValueBase {
    idc = 2973;
    AP_POS(0.56,0.263,0.2,0.028)
};
class EnvWindSet_Admin: AP_SetBase {
    idc = 2974;
    onButtonClick = "[""wind""] call life_fnc_adminEnvironment;";
    AP_POS(0.775,0.263,0.225,0.028)
};
class EnvTimeHeader_Admin: AP_HeaderBase {
    idc = 2950;
    text = "$STR_Admin_Time";
    AP_POS(0,0.323,1,0.022)
};
class EnvTimeSlider_Admin: AP_SliderBase {
    idc = 2951;
    onSliderPosChanged = "[""slider"",_this select 1] call life_fnc_adminEnvironment;";
    AP_POS(0,0.35,0.55,0.028)
};
class EnvTimeValue_Admin: AP_ValueBase {
    idc = 2952;
    text = "00:00";
    AP_POS(0.56,0.35,0.2,0.028)
};
class EnvTimeSet_Admin: AP_SetBase {
    idc = 2953;
    onButtonClick = "[""time""] call life_fnc_adminEnvironment;";
    AP_POS(0.775,0.35,0.225,0.028)
};
class EnvClose_Admin: AP_CloseBase {
    idc = 2958;
    AP_CLOSE_POS
};

//--- ESP: tick what to show, distance (slider or typed), All Off (fn_adminEsp.sqf)
class EspShowHeader_Admin: AP_HeaderBase {
    idc = 2975;
    text = "$STR_Admin_EspShow";
    AP_POS(0,0,1,0.022)
};
class EspPlayersCheck_Admin: Life_Checkbox {
    idc = 2976;
    onCheckedChanged = "[""check"",0,(_this select 1) isEqualTo 1] call life_fnc_adminEsp;";
    x = AP_X(0.01);
    y = AP_Y(0.03);
    w = 0.0225 * safezoneH;
    h = AP_H(0.03);
};
class EspPlayersLabel_Admin: Life_RscText {
    idc = 2977;
    text = "$STR_Admin_EspPlayers";
    colorText[] = {0.2,1,0.2,1}; //Green
    x = AP_X(0.01) + 0.026 * safezoneH;
    y = AP_Y(0.03);
    w = AP_W(0.85);
    h = AP_H(0.03);
};
class EspVehiclesCheck_Admin: EspPlayersCheck_Admin {
    idc = 2978;
    onCheckedChanged = "[""check"",1,(_this select 1) isEqualTo 1] call life_fnc_adminEsp;";
    y = AP_Y(0.065);
};
class EspVehiclesLabel_Admin: EspPlayersLabel_Admin {
    idc = 2979;
    text = "$STR_Admin_EspVehicles";
    colorText[] = {0.3,0.6,1,1}; //Blue
    y = AP_Y(0.065);
};
class EspObjectsCheck_Admin: EspPlayersCheck_Admin {
    idc = 2980;
    onCheckedChanged = "[""check"",2,(_this select 1) isEqualTo 1] call life_fnc_adminEsp;";
    y = AP_Y(0.1);
};
class EspObjectsLabel_Admin: EspPlayersLabel_Admin {
    idc = 2981;
    text = "$STR_Admin_EspObjects";
    colorText[] = {1,0.9,0.2,1}; //Yellow
    y = AP_Y(0.1);
};
class EspItemsCheck_Admin: EspPlayersCheck_Admin {
    idc = 2982;
    onCheckedChanged = "[""check"",3,(_this select 1) isEqualTo 1] call life_fnc_adminEsp;";
    y = AP_Y(0.135);
};
class EspItemsLabel_Admin: EspPlayersLabel_Admin {
    idc = 2983;
    text = "$STR_Admin_EspItems";
    colorText[] = {1,0.4,0.85,1}; //Pink
    y = AP_Y(0.135);
};
class EspDistHeader_Admin: AP_HeaderBase {
    idc = 2984;
    text = "$STR_Admin_EspDistance";
    AP_POS(0,0.18,1,0.022)
};
class EspDistSlider_Admin: AP_SliderBase {
    idc = 2985;
    onSliderPosChanged = "[""slider"",_this select 1] call life_fnc_adminEsp;";
    AP_POS(0,0.207,0.55,0.028)
};
class EspDistValue_Admin: AP_EditBase {
    idc = 2986;
    text = "1000";
    maxChars = 4;
    tooltip = "$STR_Admin_EspDistance_Tip";
    AP_POS(0.56,0.207,0.2,0.028)
};
class EspDistSet_Admin: AP_SetBase {
    idc = 2987;
    onButtonClick = "[""set""] call life_fnc_adminEsp;";
    AP_POS(0.775,0.207,0.225,0.028)
};
class EspAllOff_Admin: AP_ButtonBase {
    idc = 2988;
    text = "$STR_Admin_EspAllOff";
    onButtonClick = "[""alloff""] call life_fnc_adminEsp;";
    AP_POS(0,0.505,1,0.028)
};
class EspClose_Admin: AP_CloseBase {
    idc = 2995;
    AP_CLOSE_POS
};

//--- Admin Logs: search box, log list (newest first), the selected line in full, Refresh (fn_adminLogs.sqf)
class LogsSearch_Admin: AP_EditBase {
    idc = 2998;
    tooltip = "$STR_Admin_LogsSearch_Tip";
    onKeyUp = "[""fill""] call life_fnc_adminLogs;";
    AP_POS(0,0,1,0.03)
};
class LogsList_Admin: Life_RscListBox {
    idc = 2996;
    text = "";
    sizeEx = 0.03;
    onLBSelChanged = "[""select""] call life_fnc_adminLogs;";
    AP_POS(0,0.035,1,0.33)
};
class LogsInfoBg_Admin: Life_RscText {
    idc = 3002;
    text = "";
    colorBackground[] = {0,0,0,0.7};
    AP_POS(0,0.37,1,0.128)
};
class LogsInfoGroup_Admin: Life_RscControlsGroup {
    idc = 3001;
    AP_POS(0,0.37,1,0.128)

    class Controls {
        class LogsInfo_Admin: Life_RscStructuredText {
            idc = 2997;
            text = "";
            x = 0;
            y = 0;
            w = AP_W(0.925);
            h = AP_H(0.125);
        };
    };
};
class LogsRefresh_Admin: AP_ButtonBase {
    idc = 2999;
    text = "$STR_Admin_LogsRefresh";
    onButtonClick = "[""refresh""] call life_fnc_adminLogs;";
    AP_POS(0,0.505,1,0.028)
};
class LogsClose_Admin: AP_CloseBase {
    idc = 3000;
    AP_CLOSE_POS
};

//--- Killfeed Logs: search box, kills (newest first), the selected kill in full, Refresh (fn_adminKillLogs.sqf)
class KillsSearch_Admin: AP_EditBase {
    idc = 3015;
    tooltip = "$STR_Admin_KillLogsSearch_Tip";
    onKeyUp = "[""fill""] call life_fnc_adminKillLogs;";
    AP_POS(0,0,1,0.03)
};
class KillsList_Admin: Life_RscListBox {
    idc = 3016;
    text = "";
    sizeEx = 0.03;
    onLBSelChanged = "[""select""] call life_fnc_adminKillLogs;";
    AP_POS(0,0.035,1,0.33)
};
class KillsInfoBg_Admin: Life_RscText {
    idc = 3017;
    text = "";
    colorBackground[] = {0,0,0,0.7};
    AP_POS(0,0.37,1,0.128)
};
class KillsInfoGroup_Admin: Life_RscControlsGroup {
    idc = 3018;
    AP_POS(0,0.37,1,0.128)

    class Controls {
        class KillsInfo_Admin: Life_RscStructuredText {
            idc = 3019;
            text = "";
            x = 0;
            y = 0;
            w = AP_W(0.925);
            h = AP_H(0.125);
        };
    };
};
class KillsRefresh_Admin: AP_ButtonBase {
    idc = 3020;
    text = "$STR_Admin_LogsRefresh";
    onButtonClick = "[""refresh""] call life_fnc_adminKillLogs;";
    AP_POS(0,0.505,1,0.028)
};
class KillsClose_Admin: AP_CloseBase {
    idc = 3021;
    AP_CLOSE_POS
};

//--- Police Logs: search box, police actions (newest first), the selected line in full, Refresh (core\police\fn_policeLogs.sqf)
class PoliceLogsSearch_Admin: AP_EditBase {
    idc = 3042;
    tooltip = "$STR_PLog_Search_Tip";
    onKeyUp = "[""fill"",true] call life_fnc_policeLogs;";
    AP_POS(0,0,1,0.03)
};
class PoliceLogsList_Admin: Life_RscListBox {
    idc = 3043;
    text = "";
    sizeEx = 0.03;
    onLBSelChanged = "[""select"",true] call life_fnc_policeLogs;";
    AP_POS(0,0.035,1,0.33)
};
class PoliceLogsInfoBg_Admin: Life_RscText {
    idc = 3044;
    text = "";
    colorBackground[] = {0,0,0,0.7};
    AP_POS(0,0.37,1,0.128)
};
class PoliceLogsInfoGroup_Admin: Life_RscControlsGroup {
    idc = 3045;
    AP_POS(0,0.37,1,0.128)

    class Controls {
        class PoliceLogsInfo_Admin: Life_RscStructuredText {
            idc = 3046;
            text = "";
            x = 0;
            y = 0;
            w = AP_W(0.925);
            h = AP_H(0.125);
        };
    };
};
class PoliceLogsRefresh_Admin: AP_ButtonBase {
    idc = 3047;
    text = "$STR_Admin_LogsRefresh";
    onButtonClick = "[""refresh"",true] call life_fnc_policeLogs;";
    AP_POS(0,0.505,1,0.028)
};
class PoliceLogsClose_Admin: AP_CloseBase {
    idc = 3048;
    AP_CLOSE_POS
};

//--- Emergency Status: state, pick one, justification, Declare / End (core\esms\fn_esmsPanel.sqf)
class EsmsInfo_Admin: AP_InfoBoxBase {
    idc = 3022;
    AP_POS(0,0,1,0.2)
};
class EsmsState_Admin: Life_RscCombo {
    idc = 3023;
    tooltip = "$STR_ESMS_State_Tip";
    AP_POS(0,0.21,1,0.03)
};
class EsmsReasonLabel_Admin: Life_RscText {
    idc = 3024;
    text = "$STR_Police_RvJustification";
    colorText[] = {0.71,0.71,0.71,1};
    sizeEx = 0.03;
    AP_POS(0,0.248,1,0.022)
};
class EsmsReason_Admin: AP_EditBase {
    idc = 3025;
    maxChars = 150;
    AP_POS(0,0.272,1,0.03)
};
class EsmsDeclare_Admin: AP_ButtonBase {
    idc = 3026;
    text = "$STR_ESMS_Declare";
    colorBackground[] = {0.15,0.6,0.2,0.75};
    onButtonClick = "[""declare""] spawn life_fnc_esmsPanel;";
    AP_POS(0,0.312,0.4875,0.028)
};
class EsmsEnd_Admin: AP_ButtonBase {
    idc = 3027;
    text = "$STR_ESMS_End";
    colorBackground[] = {0.7,0.15,0.15,0.75};
    onButtonClick = "[""end""] spawn life_fnc_esmsPanel;";
    AP_POS(0.5125,0.312,0.4875,0.028)
};
//Admin only: set the state now (no justification needed) / back to Normal now (no 15 minutes)
class EsmsForceDeclare_Admin: AP_ButtonBase {
    idc = 3029;
    text = "$STR_ESMS_ForceDeclare";
    colorBackground[] = {0.35,0.7,0.95,0.75};
    onButtonClick = "[""forcedeclare""] spawn life_fnc_esmsPanel;";
    AP_POS(0,0.348,0.4875,0.028)
};
class EsmsForceReset_Admin: AP_ButtonBase {
    idc = 3030;
    text = "$STR_ESMS_ForceReset";
    colorBackground[] = {0.95,0.45,0.7,0.75};
    onButtonClick = "[""forcereset""] spawn life_fnc_esmsPanel;";
    AP_POS(0.5125,0.348,0.4875,0.028)
};
class EsmsClose_Admin: AP_CloseBase {
    idc = 3028;
    AP_CLOSE_POS
};

//--- Admin Message: pick a player, type a message, Player / Chat / Server Msg (fn_adminMessage.sqf)
class MsgPlayerLabel_Admin: Life_RscText {
    idc = 3031;
    text = "$STR_Admin_MsgPlayer";
    colorText[] = {0.71,0.71,0.71,1};
    sizeEx = 0.03;
    AP_POS(0,0,1,0.022)
};
class MsgPlayer_Admin: Life_RscCombo {
    idc = 3032;
    tooltip = "$STR_Admin_MsgPlayer_Tip";
    AP_POS(0,0.024,1,0.03)
};
class MsgTextLabel_Admin: MsgPlayerLabel_Admin {
    idc = 3033;
    text = "$STR_Admin_MsgText";
    AP_POS(0,0.064,1,0.022)
};
class MsgText_Admin: AP_EditBase {
    idc = 3034;
    style = 16; //Multi-line
    maxChars = 400;
    tooltip = "$STR_Admin_MsgText_Tip";
    AP_POS(0,0.088,1,0.18)
};
class MsgSendPlayer_Admin: AP_ButtonBase {
    idc = 3035;
    text = "$STR_Admin_MsgSendPlayer";
    tooltip = "$STR_Admin_MsgSendPlayer_Tip";
    onButtonClick = "[""player""] call life_fnc_adminMessage;";
    AP_POS(0,0.278,0.32,0.028)
};
class MsgSendChat_Admin: AP_ButtonBase {
    idc = 3036;
    text = "$STR_Admin_MsgSendChat";
    tooltip = "$STR_Admin_MsgSendChat_Tip";
    colorBackground[] = {0.7,0.15,0.15,0.75};
    onButtonClick = "[""chat""] call life_fnc_adminMessage;";
    AP_POS(0.34,0.278,0.32,0.028)
};
class MsgSendServer_Admin: AP_ButtonBase {
    idc = 3037;
    text = "$STR_Admin_MsgSendServer";
    tooltip = "$STR_Admin_MsgSendServer_Tip";
    onButtonClick = "[""server""] call life_fnc_adminMessage;";
    AP_POS(0.68,0.278,0.32,0.028)
};
class MsgClose_Admin: AP_CloseBase {
    idc = 3038;
    AP_CLOSE_POS
};

//--- Jail: who, status (police / admin jail), minutes + reason, Jail, Release / Unjail (fn_adminJail.sqf)
class JailInfo_Admin: AP_InfoBoxBase {
    idc = 3005;
    AP_POS(0,0,1,0.075)
};
class JailStatus_Admin: AP_InfoBoxBase {
    idc = 3012;
    AP_POS(0,0.08,1,0.1)
};
class JailMinutesLabel_Admin: Life_RscText {
    idc = 3007;
    text = "$STR_Admin_JailMinutes";
    colorText[] = {0.71,0.71,0.71,1};
    sizeEx = 0.03;
    AP_POS(0,0.188,1,0.022)
};
class JailMinutes_Admin: AP_EditBase {
    idc = 3006;
    text = "10";
    maxChars = 4;
    tooltip = "$STR_Admin_JailMinutes_Tip";
    AP_POS(0,0.212,1,0.03)
};
class JailReasonLabel_Admin: JailMinutesLabel_Admin {
    idc = 3008;
    text = "$STR_Admin_JailReason";
    AP_POS(0,0.248,1,0.022)
};
class JailReason_Admin: AP_EditBase {
    idc = 3009;
    maxChars = 100;
    tooltip = "$STR_Admin_JailReason_Tip";
    AP_POS(0,0.272,1,0.03)
};
class JailGo_Admin: AP_ButtonBase {
    idc = 3010;
    text = "$STR_Admin_Jail";
    colorBackground[] = {0.7,0.15,0.15,0.6};
    onButtonClick = "[""jail""] spawn life_fnc_adminJail;";
    AP_POS(0,0.312,1,0.028)
};
class JailRelease_Admin: AP_ButtonBase {
    idc = 3013;
    text = "$STR_Admin_Release";
    tooltip = "$STR_Admin_Release_Tip";
    onButtonClick = "[""release""] spawn life_fnc_adminJail;";
    AP_POS(0,0.347,0.4875,0.028)
};
class JailUnjail_Admin: AP_ButtonBase {
    idc = 3014;
    text = "$STR_Admin_Unjail";
    tooltip = "$STR_Admin_Unjail_Tip";
    onButtonClick = "[""unjail""] spawn life_fnc_adminJail;";
    AP_POS(0.5125,0.347,0.4875,0.028)
};
class JailClose_Admin: AP_CloseBase {
    idc = 3011;
    AP_CLOSE_POS
};

#undef AP_X
#undef AP_W
#undef AP_Y
#undef AP_H
#undef AP_POS
#undef AP_CLOSE_POS
