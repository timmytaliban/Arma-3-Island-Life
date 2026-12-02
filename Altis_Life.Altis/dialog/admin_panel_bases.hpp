/*
    Base classes for the admin panels (admin_panels.hpp). They're here, outside any dialog,
    because every class inside a dialog's "controls" is created as a control: bases inside
    would show up on screen. No positions here: each panel control sets its own.
*/
#define APB_COLOUR "(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])"

class AP_HeaderBase: Life_RscText {
    idc = -1;
    colorBackground[] = {APB_COLOUR, 0.5};
    text = "";
};

class AP_ButtonBase: Life_RscButtonMenu {
    idc = -1;
    text = "";
    tooltip = "";
    colorBackground[] = {APB_COLOUR, 0.5};
};

class AP_CloseBase: AP_ButtonBase {
    text = "$STR_Global_CloseMenu";
    tooltip = "$STR_Admin_LicenseClose_Tip";
    onButtonClick = "[""info""] call life_fnc_adminSetPanel;";
};

class AP_InfoBoxBase: Life_RscStructuredText {
    idc = -1;
    text = "";
    colorBackground[] = {0,0,0,0.7};
};

class AP_EditBase: Life_RscEdit {
    idc = -1;
    text = "";
};

class AP_SliderBase: life_RscXSliderH {
    idc = -1;
    text = "";
};

class AP_ValueBase: Life_RscText {
    idc = -1;
    text = "0%";
    style = 2; //centred
};

class AP_SetBase: AP_ButtonBase {
    text = "$STR_Admin_Set";
};

#undef APB_COLOUR
