#include "..\script_macros.hpp"
/*
    File: configuration.sqf
    Author:

    Description:
    Master Life Configuration File
    This file is to setup variables for the client, there are still other configuration files in the system

*****************************
****** Backend Variables *****
*****************************
*/
life_action_delay = time;
life_trunk_vehicle = objNull;
life_session_completed = false;
life_garage_store = false;
life_session_tries = 0;
life_siren_active = false;
life_clothing_filter = 0;
life_redgull_effect = time;
life_is_processing = false;
life_bail_paid = false;
life_impound_inuse = false;
life_action_inUse = false;
life_drop_inUse = false;
life_drop_lastTime = -1;
life_spikestrip = objNull;
life_knockout = false;
life_interrupted = false;
life_respawned = false;
life_removeWanted = false;
life_action_gathering = false;
life_god = false;
life_admin_tpPending = false;
life_admin_vitemsMode = false;
life_admin_licenseMode = false;
life_admin_licTarget = objNull;
life_admin_licSide = "civ"; //License Menu side dropdown: "civ", "cop" or "med" (fn_adminLicenses.sqf)
life_admin_blacklistMode = false;
life_admin_blTarget = objNull;
life_admin_levelMode = "";
life_admin_lvlTarget = objNull;
life_admin_infoTarget = objNull;
life_admin_compMode = false;
life_admin_envMode = false;
life_admin_pitemsMode = false;
life_admin_piTarget = objNull;
life_admin_piChecked = [];
life_admin_espMode = false; //ESP panel open (fn_adminEsp.sqf)
life_admin_esp = [false,false,false,false]; //ESP on for: players, vehicles, objects, virtual items
life_admin_espDist = 1000; //ESP distance in metres (max 4000)
life_admin_espCache = []; //What ESP draws: [[object, colour, label, height], ...]
life_admin_moneyMode = ""; //"cash" / "bank" while the Modify Cash / Bank Money panel is open (fn_adminMoney.sqf)
life_admin_infoMoney = [objNull,0,0]; //Last player info received: [unit, bank, cash] (fn_adminInfo.sqf)
life_admin_cmdMeta = []; //Admin command list rows, for logging (fn_adminCommandList.sqf / fn_adminExecute.sqf)
life_admin_logsMode = false; //Admin Logs panel open (fn_adminLogs.sqf)
life_admin_jailMode = false; //Jail panel open (fn_adminJail.sqf)
life_admin_jailed = false; //THIS player is in an admin jail (fn_adminJailReceive.sqf): not saved as a police arrest
life_admin_release = false; //Set by an admin's Release (fn_adminJailRelease.sqf): ends a police jail early (fn_jailMe.sqf)
life_admin_jailStatus = []; //Jail panel: [UID, police jailed, admin jail [seconds, reason, admin] or []] (fn_adminJailInfo.sqf)
life_admin_logData = []; //Admin logs from the server, newest first (fn_adminLogList.sqf)
life_admin_killLogsMode = false; //Killfeed Logs panel open (fn_adminKillLogs.sqf)
life_admin_killLogData = []; //Kill logs from the server, newest first (fn_adminKillLogList.sqf)
life_admin_reloadSel = ""; //Refresh button: admin menu player to select again (fn_adminReload.sqf)
life_sa_reload = []; //Refresh button: Super Admin Menu [UID, list mode, side] to restore (fn_adminReload.sqf)
life_sa_selected = ""; //Super Admin Menu: selected player's UID (fn_saPlayerInfo.sqf)
life_sa_record = []; //Super Admin Menu: selected player's saved record
life_sa_rows = []; //Super Admin Menu: player list rows (fn_saPlayerList.sqf)
life_sa_listMode = "online"; //Super Admin Menu: "online" or "all"
life_sa_cmdNames = []; //Super Admin Menu: command names per row, for the log
life_sa_noReload = false;
life_sa_live = []; //Super Admin Menu: live info from the selected player's game [UID, Steam name, carry, max weight, virtual items] (fn_adminInfo.sqf)
life_sa_searchBy = "name"; //Super Admin Menu player list: "name" or "uid" (shown / searched)
life_sa_side = "civ"; //Super Admin Menu side dropdown: "civ", "cop" or "med"
life_sa_panel = "info"; //Super Admin Menu centre panel (fn_saSetPanel.sqf)
life_sa_itemsChecked = []; //Super Admin Menu Manage Virtual Items: ticked item classes
life_sa_editMode = ""; //Super Admin Menu single-value command open: "coplevel", "medlevel", "bank", "cash", "blacklist" (fn_saEdit.sqf)
life_sa_vehChecked = []; //Super Admin Menu Manage Vehicles: ticked vehicle ids
life_sa_trunkChecked = []; //Super Admin Menu Manage Vehicles: ticked trunk items "<vehicle id>:<item class>"
life_sa_houseData = []; //Super Admin Menu Manage Houses: houses from the server (fn_saPanelData.sqf)
life_sa_houseView = "list"; //"list" (houses) or "info" (one house)
life_sa_houseId = -1; //House shown in the Info view
life_sa_houseUid = ""; //Player the house list is for
life_sa_houseShow = "virtual"; //Info view shows "virtual" items or "gear"
life_sa_houseChecked = []; //Ticked items "boxId|kind|class"
life_sa_houseMapPos = []; //Manage Houses map: the selected house's position (red dot)
life_sa_gangData = []; //Super Admin Menu Manage Gangs: gangs from the server (fn_saGangsData.sqf)
life_admin_fly = false;
life_admin_flyGodBefore = false;
life_admin_flyPos = [0,0,0];
life_admin_flyLast = 0;
life_admin_flyKeys = [];
life_admin_infAmmo = false;
life_admin_infAmmoEH = -1;
life_admin_noRecoil = false;
life_admin_noStamina = false;
life_admin_wantedMode = false;
life_wanted_mode = "wanted";
life_wanted_cache = [];
life_wanted_selected = [];
life_police_dbMode = false;
life_police_dbList = "online";
life_police_dbWanted = [];
life_police_dbSelected = [];
life_police_rvMode = false;
life_police_patrolMode = false; //Patrol Missions panel open (fn_policePatrol.sqf)
life_police_esmsMode = false;
life_admin_esmsMode = false;
life_admin_msgMode = false;
life_esms_panelOpen = false;
life_cp_active = false; //Checkpoint Builder open (core\checkpoint\fn_cpBuilder.sqf)
life_cp_pending = false;
life_cp_hover = objNull;
life_police_patrolActive = false; //On a patrol
life_police_patrolPoint = ""; //Current patrol point (marker name)
life_police_patrolReward = 0; //Its full reward
life_police_patrolState = ""; //"En route" / "Holding: 01:23 left"
life_police_patrolRecent = []; //Points completed, oldest first (the next can't be one of the last patrol_recent_exclude)
life_police_patrolCount = 0; //Patrol points completed this session
life_police_patrolEarned = 0; //Earned from them this session
life_police_patrolTask = taskNull; //The patrol task
life_police_patrolMapPos = []; //Patrol point position, for the panel's map
life_police_rvTarget = objNull;
life_police_rvChecked = [];
life_frozen = false;
life_save_gear = [];
life_container_activeObj = objNull;
life_disable_getIn = false;
life_disable_getOut = false;
life_admin_debug = false;
life_civ_position = [];
life_markers = false;
life_markers_active = false;
life_canpay_bail = true;
life_storagePlacing = scriptNull;
life_hideoutBuildings = [];
life_firstSpawn = true;

//Settings
life_settings_enableNewsBroadcast = profileNamespace getVariable ["life_enableNewsBroadcast", true];
life_settings_enableSidechannel = profileNamespace getVariable ["life_enableSidechannel", true];
life_settings_tagson = profileNamespace getVariable ["life_settings_tagson", true];
life_settings_revealObjects = profileNamespace getVariable ["life_settings_revealObjects", true];
life_settings_viewDistanceFoot = profileNamespace getVariable ["life_viewDistanceFoot", 1250];
life_settings_viewDistanceCar = profileNamespace getVariable ["life_viewDistanceCar", 1250];
life_settings_viewDistanceAir = profileNamespace getVariable ["life_viewDistanceAir", 1250];

//Uniform price (0),Hat Price (1),Glasses Price (2),Vest Price (3),Backpack Price (4)
life_clothing_purchase = [-1, -1, -1, -1, -1];
/*
*****************************
****** Weight Variables *****
*****************************
*/
life_maxWeight = LIFE_SETTINGS(getNumber, "total_maxWeight");
life_carryWeight = 0; //Represents the players current inventory weight (MUST START AT 0).

/*
*****************************
****** Life Variables *******
*****************************
*/
life_net_dropped = false;
life_use_atm = true;
life_is_arrested = false;
life_is_alive = false;
life_delivery_in_progress = false;
life_thirst = 100;
life_hunger = 100;
life_survival_mods = []; //Item effects on thirst / hunger speed: life_fnc_survivalModifier
life_buffs = []; //Active buffs [[class, ends at (time)], ...]: life_fnc_buffApply (Config_Buffs.hpp)
life_buff_stamina = 0; //Totals from the active buffs (life_fnc_buffRefresh)
life_buff_sway = 1;
life_buff_thirst = 1;
life_buff_hunger = 1;
life_buff_limbProtect = false; //A buff stops arm / leg injuries (fn_buffRefresh.sqf, fn_handleDamage.sqf)
life_buff_hover = -1; //Buff icon the mouse is over in the player menu (fn_buffTooltips.sqf)
CASH = 0;

life_istazed = false;
life_isknocked = false;
life_vehicles = [];

/*
    Master Array of items?
*/
//Setup variable inv vars.
{
    missionNamespace setVariable [ITEM_VARNAME(configName _x), 0];
} forEach ("true" configClasses (missionConfigFile >> "VirtualItems"));

//Every object classname a virtual item can be dropped as (dropModel in Config_vItems.hpp).
//Used by the pickup key (fn_actionKeyHandler.sqf) and fn_revealObjects.sqf.
life_vItem_dropModels = [];
{
    life_vItem_dropModels pushBackUnique ITEM_DROPMODEL(configName _x);
} forEach ("true" configClasses (missionConfigFile >> "VirtualItems"));

/* Setup the BLAH! */
{
    _varName = getText(_x >> "variable");
    _sideFlag = getText(_x >> "side");

    missionNamespace setVariable [LICENSE_VARNAME(_varName,_sideFlag), false];
} forEach ("true" configClasses (missionConfigFile >> "Licenses"));

/* Setup life_hideoutBuildings */
{
    _building = nearestBuilding getMarkerPos _x; 
    life_hideoutBuildings pushBack _building
} forEach (LIFE_SETTINGS(getArray,"gang_area"));
