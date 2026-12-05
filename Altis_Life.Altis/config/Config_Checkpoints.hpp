/*
    File: Config_Checkpoints.hpp

    Police Checkpoint Builder (Police Menu > Checkpoint Builder).
    Officers place items from a free camera, like Zeus. Each item costs its
    price, from the officer's bank. Items stay until removed (Delete key in the
    builder, or the admin command "Remove Checkpoints"), and are deleted when
    the officer who placed them leaves the game.

    Client: core\checkpoint\fn_cpBuilder.sqf   Server: life_server\Functions\Systems\fn_checkpointPlace.sqf / fn_checkpointRemove.sqf
*/
class Checkpoints {
    copLevel = 2;           //Lowest police rank (coplevel) that can use the builder
    maxObjects = 20;        //Most items one officer can have placed at once
    placeRange = 20;        //Items can only be placed this far (metres) from the officer
    cameraRange = 20;       //The builder camera can't go further than this from the officer (metres; keep it the same as placeRange)
    cameraMaxHeight = 10;   //...or more than this above the officer (metres)

    adminLevel = 2;         //Admin level for the admin command "Remove Checkpoints"
    adminRemoveRadius = 50; //"Remove Checkpoints": removes every item within this many metres of the map click

    //Building exclusion zones: {marker name, radius in metres}. No items can be
    //placed inside, the camera can't enter, and the builder can't be opened inside.
    //A marker that doesn't exist in the mission is ignored.
    exclusionZones[] = {
        {"civ_spawn_1", 150},
        {"civ_spawn_2", 150},
        {"civ_spawn_3", 150},
        {"civ_spawn_4", 150},
        {"jail_marker", 100},
        {"Rebelop", 250},
        {"Rebelop_1", 250},
        {"Rebelop_2", 250}
    };

    //The items, in the order they're listed in the builder.
    //displayName: plain text or a stringtable key. className: CfgVehicles class. price: $ from the bank.
    //An item whose className doesn't exist is left out of the list.
    class Items {
        class cone        { displayName = "Road Cone";                 className = "RoadCone_F";                  price = 50; };
        class coneLight   { displayName = "Road Cone (Light)";         className = "RoadCone_L_F";                price = 100; };
        class barrierS    { displayName = "Road Barrier (Small)";      className = "RoadBarrier_small_F";         price = 150; };
        class barrier     { displayName = "Road Barrier";              className = "RoadBarrier_F";               price = 250; };
        class tape        { displayName = "Police Tape";               className = "Land_TapeSign_F";             price = 50; };
        class cncBarrier  { displayName = "Concrete Barrier";          className = "Land_CncBarrier_F";           price = 300; };
        class cncStripes  { displayName = "Concrete Barrier (Stripes)"; className = "Land_CncBarrier_stripes_F";  price = 300; };
        class cncMedium   { displayName = "Concrete Wall";             className = "Land_CncBarrierMedium_F";     price = 500; };
        class cncMedium4  { displayName = "Concrete Wall (Long)";      className = "Land_CncBarrierMedium4_F";    price = 1000; };
        class bagShort    { displayName = "Sandbag Wall (Short)";      className = "Land_BagFence_Short_F";       price = 200; };
        class bagLong     { displayName = "Sandbag Wall (Long)";       className = "Land_BagFence_Long_F";        price = 350; };
        class bagRound    { displayName = "Sandbag Wall (Round)";      className = "Land_BagFence_Round_F";       price = 350; };
        class lightSingle { displayName = "Floodlight";                className = "Land_PortableLight_single_F"; price = 400; };
        class lightDouble { displayName = "Floodlight (Double)";       className = "Land_PortableLight_double_F"; price = 600; };
        class razorwire   { displayName = "Razor Wire";                className = "Land_Razorwire_F";            price = 500; };
        class shelter     { displayName = "Concrete Shelter";          className = "Land_CncShelter_F";           price = 400; };
    };
};
