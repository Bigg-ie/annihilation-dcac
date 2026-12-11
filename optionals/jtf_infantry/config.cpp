#define JTF_STANDARD_LINKED_ITEMS "ItemMap", "ItemCompass", "ItemWatch", "ItemRadio", "rhsusf_ANPVS_15"
#define JTF_PERSONAL_GEAR "ACE_EarPlugs", "ACE_fieldDressing", "ACE_fieldDressing", "ACE_packingBandage", "ACE_tourniquet"
#define JTF_RIFLE_AMMO "rhs_mag_30Rnd_556x45_M855A1_Stanag"
#define JTF_RIFLE_MAGAZINES JTF_RIFLE_AMMO, JTF_RIFLE_AMMO, JTF_RIFLE_AMMO, JTF_RIFLE_AMMO, JTF_RIFLE_AMMO, JTF_RIFLE_AMMO
#define JTF_THROWABLES "rhs_mag_m67", "SmokeShell"
#define JTF_PRIMARY(WEAPON) weapons[] = {WEAPON, "Throw", "Put"}; respawnWeapons[] = {WEAPON, "Throw", "Put"}
#define JTF_LINKED(VEST,HELMET) linkedItems[] = {VEST, HELMET, JTF_STANDARD_LINKED_ITEMS}; respawnLinkedItems[] = {VEST, HELMET, JTF_STANDARD_LINKED_ITEMS}
#define JTF_MEMBER(NAME,TYPE,RANK,X,Y) class NAME { side = 1; vehicle = TYPE; rank = RANK; position[] = {X,Y,0}; }

class CfgPatches {
    class DCAC_JTF_Infantry {
        requiredVersion = 2.10;
        requiredAddons[] = {
            "DCAC_JTF_Equipment",
            "rhsusf_c_troops",
            "rhsusf_c_weapons",
            "ace_hearing",
            "ace_medical_treatment",
            "ace_maptools",
            "rhsusf_c_m1a2",
            "RHS_US_A2Port_Armor",
            "rhsusf_c_stryker",
            "UK3CB_Factions_Vehicles_LAV25",
            "UK3CB_Factions_Vehicles_AAV"
        };
        units[] = {
            "DCAC_JTF_Army_Rifleman",
            "DCAC_JTF_Army_Leader",
            "DCAC_JTF_Army_Grenadier",
            "DCAC_JTF_Army_AutomaticRifleman",
            "DCAC_JTF_Army_MachineGunner",
            "DCAC_JTF_Army_Marksman",
            "DCAC_JTF_Army_Medic",
            "DCAC_JTF_Army_Engineer",
            "DCAC_JTF_Army_Observer",
            "DCAC_JTF_Marines_Rifleman",
            "DCAC_JTF_Marines_Leader",
            "DCAC_JTF_Marines_Grenadier",
            "DCAC_JTF_Marines_AutomaticRifleman",
            "DCAC_JTF_Marines_MachineGunner",
            "DCAC_JTF_Marines_Marksman",
            "DCAC_JTF_Marines_Medic",
            "DCAC_JTF_Marines_Engineer",
            "DCAC_JTF_Marines_Observer",
            "DCAC_JTF_Army_Abrams",            "DCAC_JTF_Army_Abrams_Arid",
            "DCAC_JTF_Army_Bradley",
            "DCAC_JTF_Army_Bradley_Arid",
            "DCAC_JTF_Army_StrykerICV",            "DCAC_JTF_Army_StrykerICV_Arid",
            "DCAC_JTF_Marines_LAV25",            "DCAC_JTF_Marines_LAV25_Arid",
            "DCAC_JTF_Marines_AAV",            "DCAC_JTF_Marines_AAV_Arid"
        };
        weapons[] = {};
    };
};

class CfgFactionClasses {
    class DCAC_JTF_Army {
        displayName = "Annihilation: U.S. Army";
        side = 1;
        priority = 2;
    };
    class DCAC_JTF_Marines {
        displayName = "Annihilation: U.S. Marines";
        side = 1;
        priority = 2;
    };
};

class CfgWeapons {
    class rhs_weap_m4a1;
    class rhs_weap_m4a1_m320;
    class rhs_weap_m27iar;
    class rhs_weap_sr25;

    class DCAC_JTF_M4A1: rhs_weap_m4a1 {
        scope = 1;
        scopeArsenal = 0;
        class LinkedItems {
            class Optic {
                slot = "CowsSlot";
                item = "rhsusf_acc_compm4";
            };
        };
    };

    class DCAC_JTF_M4A1_M320: rhs_weap_m4a1_m320 {
        scope = 1;
        scopeArsenal = 0;
        class LinkedItems {
            class Optic {
                slot = "CowsSlot";
                item = "rhsusf_acc_compm4";
            };
        };
    };

    class DCAC_JTF_M27: rhs_weap_m27iar {
        scope = 1;
        scopeArsenal = 0;
        class LinkedItems {
            class Optic {
                slot = "CowsSlot";
                item = "rhsusf_acc_ACOG_USMC";
            };
        };
    };

    class DCAC_JTF_SR25: rhs_weap_sr25 {
        scope = 1;
        scopeArsenal = 0;
        class LinkedItems {
            class Optic {
                slot = "CowsSlot";
                item = "rhsusf_acc_M8541";
            };
            class Bipod {
                slot = "UnderBarrelSlot";
                item = "rhsusf_acc_harris_bipod";
            };
        };
    };
};

class CfgVehicles {
    class rhsusf_army_ocp_rifleman;
    class rhsusf_usmc_marpat_wd_rifleman_m4;

    class DCAC_JTF_Army_Rifleman: rhsusf_army_ocp_rifleman {
        scope = 2;
        scopeCurator = 2;
        side = 1;
        faction = "DCAC_JTF_Army";
        displayName = "Army Rifleman";
        uniformClass = "rhs_uniform_cu_ocp";
        backpack = "rhsusf_assault_eagleaiii_ocp";
        JTF_PRIMARY("DCAC_JTF_M4A1");
        JTF_LINKED("rhsusf_spcs_ocp_rifleman","rhsusf_ach_helmet_ocp");
        magazines[] = {JTF_RIFLE_MAGAZINES, JTF_THROWABLES};
        respawnMagazines[] = {JTF_RIFLE_MAGAZINES, JTF_THROWABLES};
        items[] = {JTF_PERSONAL_GEAR};
        respawnItems[] = {JTF_PERSONAL_GEAR};
    };

    class DCAC_JTF_Army_Leader: DCAC_JTF_Army_Rifleman {
        displayName = "Army Team Leader";
        JTF_LINKED("rhsusf_spcs_ocp_squadleader","rhsusf_ach_helmet_ocp");
        items[] = {JTF_PERSONAL_GEAR, "ACE_MapTools"};
        respawnItems[] = {JTF_PERSONAL_GEAR, "ACE_MapTools"};
    };

    class DCAC_JTF_Army_Grenadier: DCAC_JTF_Army_Rifleman {
        displayName = "Army Grenadier";
        JTF_PRIMARY("DCAC_JTF_M4A1_M320");
        JTF_LINKED("rhsusf_spcs_ocp_grenadier","rhsusf_ach_helmet_ocp");
        magazines[] = {JTF_RIFLE_MAGAZINES, "rhs_mag_M441_HE", "rhs_mag_M441_HE", "rhs_mag_M441_HE", "rhs_mag_M441_HE", JTF_THROWABLES};
        respawnMagazines[] = {JTF_RIFLE_MAGAZINES, "rhs_mag_M441_HE", "rhs_mag_M441_HE", "rhs_mag_M441_HE", "rhs_mag_M441_HE", JTF_THROWABLES};
    };

    class DCAC_JTF_Army_AutomaticRifleman: DCAC_JTF_Army_Rifleman {
        displayName = "Army Automatic Rifleman";
        JTF_PRIMARY("rhs_weap_m249_pip_S");
        JTF_LINKED("rhsusf_spcs_ocp_saw","rhsusf_ach_helmet_ocp");
        magazines[] = {"rhsusf_200Rnd_556x45_soft_pouch", "rhsusf_200Rnd_556x45_soft_pouch", "rhsusf_200Rnd_556x45_soft_pouch", JTF_THROWABLES};
        respawnMagazines[] = {"rhsusf_200Rnd_556x45_soft_pouch", "rhsusf_200Rnd_556x45_soft_pouch", "rhsusf_200Rnd_556x45_soft_pouch", JTF_THROWABLES};
    };

    class DCAC_JTF_Army_MachineGunner: DCAC_JTF_Army_Rifleman {
        displayName = "Army Machine Gunner";
        JTF_PRIMARY("rhs_weap_m240B");
        JTF_LINKED("rhsusf_spcs_ocp_machinegunner","rhsusf_ach_helmet_ocp");
        magazines[] = {"rhsusf_100Rnd_762x51_m80a1epr", "rhsusf_100Rnd_762x51_m80a1epr", "rhsusf_100Rnd_762x51_m80a1epr", JTF_THROWABLES};
        respawnMagazines[] = {"rhsusf_100Rnd_762x51_m80a1epr", "rhsusf_100Rnd_762x51_m80a1epr", "rhsusf_100Rnd_762x51_m80a1epr", JTF_THROWABLES};
    };

    class DCAC_JTF_Army_Marksman: DCAC_JTF_Army_Rifleman {
        displayName = "Army Designated Marksman";
        JTF_PRIMARY("DCAC_JTF_SR25");
        magazines[] = {"rhsusf_20Rnd_762x51_SR25_m118_special_Mag", "rhsusf_20Rnd_762x51_SR25_m118_special_Mag", "rhsusf_20Rnd_762x51_SR25_m118_special_Mag", "rhsusf_20Rnd_762x51_SR25_m118_special_Mag", JTF_THROWABLES};
        respawnMagazines[] = {"rhsusf_20Rnd_762x51_SR25_m118_special_Mag", "rhsusf_20Rnd_762x51_SR25_m118_special_Mag", "rhsusf_20Rnd_762x51_SR25_m118_special_Mag", "rhsusf_20Rnd_762x51_SR25_m118_special_Mag", JTF_THROWABLES};
    };

    class DCAC_JTF_Army_Medic: DCAC_JTF_Army_Rifleman {
        displayName = "Army Combat Medic";
        JTF_LINKED("rhsusf_spcs_ocp_medic","rhsusf_ach_helmet_ocp");
        attendant = 1;
        items[] = {JTF_PERSONAL_GEAR, "ACE_fieldDressing", "ACE_packingBandage", "ACE_tourniquet", "ACE_epinephrine", "ACE_salineIV_500"};
        respawnItems[] = {JTF_PERSONAL_GEAR, "ACE_fieldDressing", "ACE_packingBandage", "ACE_tourniquet", "ACE_epinephrine", "ACE_salineIV_500"};
    };

    class DCAC_JTF_Army_Engineer: DCAC_JTF_Army_Rifleman {
        displayName = "Army Combat Engineer";
        engineer = 1;
        items[] = {JTF_PERSONAL_GEAR, "ToolKit", "ACE_EntrenchingTool"};
        respawnItems[] = {JTF_PERSONAL_GEAR, "ToolKit", "ACE_EntrenchingTool"};
    };

    class DCAC_JTF_Army_Observer: DCAC_JTF_Army_Rifleman {
        displayName = "Army Forward Observer";
        weapons[] = {"DCAC_JTF_M4A1", "DCAC_JTF_Laserdesignator", "Throw", "Put"};
        respawnWeapons[] = {"DCAC_JTF_M4A1", "DCAC_JTF_Laserdesignator", "Throw", "Put"};
        magazines[] = {JTF_RIFLE_MAGAZINES, JTF_THROWABLES, "Laserbatteries"};
        respawnMagazines[] = {JTF_RIFLE_MAGAZINES, JTF_THROWABLES, "Laserbatteries"};
    };

    class DCAC_JTF_Marines_Rifleman: rhsusf_usmc_marpat_wd_rifleman_m4 {
        scope = 2;
        scopeCurator = 2;
        side = 1;
        faction = "DCAC_JTF_Marines";
        displayName = "Marine Rifleman";
        uniformClass = "rhs_uniform_FROG01_wd";
        backpack = "rhsusf_assault_eagleaiii_coy";
        JTF_PRIMARY("DCAC_JTF_M27");
        JTF_LINKED("rhsusf_mbav_rifleman","rhsusf_lwh_helmet_marpatwd");
        magazines[] = {JTF_RIFLE_MAGAZINES, JTF_THROWABLES};
        respawnMagazines[] = {JTF_RIFLE_MAGAZINES, JTF_THROWABLES};
        items[] = {JTF_PERSONAL_GEAR};
        respawnItems[] = {JTF_PERSONAL_GEAR};
    };

    class DCAC_JTF_Marines_Leader: DCAC_JTF_Marines_Rifleman {
        displayName = "Marine Team Leader";
        items[] = {JTF_PERSONAL_GEAR, "ACE_MapTools"};
        respawnItems[] = {JTF_PERSONAL_GEAR, "ACE_MapTools"};
    };

    class DCAC_JTF_Marines_Grenadier: DCAC_JTF_Marines_Rifleman {
        displayName = "Marine Grenadier";
        JTF_LINKED("rhsusf_mbav_grenadier","rhsusf_lwh_helmet_marpatwd");
        weapons[] = {"DCAC_JTF_M27", "rhs_weap_M320", "Throw", "Put"};
        respawnWeapons[] = {"DCAC_JTF_M27", "rhs_weap_M320", "Throw", "Put"};
        magazines[] = {JTF_RIFLE_MAGAZINES, "rhs_mag_M441_HE", "rhs_mag_M441_HE", "rhs_mag_M441_HE", "rhs_mag_M441_HE", JTF_THROWABLES};
        respawnMagazines[] = {JTF_RIFLE_MAGAZINES, "rhs_mag_M441_HE", "rhs_mag_M441_HE", "rhs_mag_M441_HE", "rhs_mag_M441_HE", JTF_THROWABLES};
    };

    class DCAC_JTF_Marines_AutomaticRifleman: DCAC_JTF_Marines_Rifleman {
        displayName = "Marine Automatic Rifleman";
    };

    class DCAC_JTF_Marines_MachineGunner: DCAC_JTF_Marines_Rifleman {
        displayName = "Marine Machine Gunner";
        JTF_PRIMARY("rhs_weap_m240G");
        JTF_LINKED("rhsusf_mbav_mg","rhsusf_lwh_helmet_marpatwd");
        magazines[] = {"rhsusf_100Rnd_762x51_m80a1epr", "rhsusf_100Rnd_762x51_m80a1epr", "rhsusf_100Rnd_762x51_m80a1epr", JTF_THROWABLES};
        respawnMagazines[] = {"rhsusf_100Rnd_762x51_m80a1epr", "rhsusf_100Rnd_762x51_m80a1epr", "rhsusf_100Rnd_762x51_m80a1epr", JTF_THROWABLES};
    };

    class DCAC_JTF_Marines_Marksman: DCAC_JTF_Marines_Rifleman {
        displayName = "Marine Designated Marksman";
        JTF_PRIMARY("DCAC_JTF_SR25");
        magazines[] = {"rhsusf_20Rnd_762x51_SR25_m118_special_Mag", "rhsusf_20Rnd_762x51_SR25_m118_special_Mag", "rhsusf_20Rnd_762x51_SR25_m118_special_Mag", "rhsusf_20Rnd_762x51_SR25_m118_special_Mag", JTF_THROWABLES};
        respawnMagazines[] = {"rhsusf_20Rnd_762x51_SR25_m118_special_Mag", "rhsusf_20Rnd_762x51_SR25_m118_special_Mag", "rhsusf_20Rnd_762x51_SR25_m118_special_Mag", "rhsusf_20Rnd_762x51_SR25_m118_special_Mag", JTF_THROWABLES};
    };

    class DCAC_JTF_Marines_Medic: DCAC_JTF_Marines_Rifleman {
        displayName = "Marine Corpsman";
        JTF_LINKED("rhsusf_mbav_medic","rhsusf_lwh_helmet_marpatwd");
        attendant = 1;
        items[] = {JTF_PERSONAL_GEAR, "ACE_fieldDressing", "ACE_packingBandage", "ACE_tourniquet", "ACE_epinephrine", "ACE_salineIV_500"};
        respawnItems[] = {JTF_PERSONAL_GEAR, "ACE_fieldDressing", "ACE_packingBandage", "ACE_tourniquet", "ACE_epinephrine", "ACE_salineIV_500"};
    };

    class DCAC_JTF_Marines_Engineer: DCAC_JTF_Marines_Rifleman {
        displayName = "Marine Combat Engineer";
        engineer = 1;
        items[] = {JTF_PERSONAL_GEAR, "ToolKit", "ACE_EntrenchingTool"};
        respawnItems[] = {JTF_PERSONAL_GEAR, "ToolKit", "ACE_EntrenchingTool"};
    };

    class DCAC_JTF_Marines_Observer: DCAC_JTF_Marines_Rifleman {
        displayName = "Marine Forward Observer";
        weapons[] = {"DCAC_JTF_M27", "DCAC_JTF_Laserdesignator", "Throw", "Put"};
        respawnWeapons[] = {"DCAC_JTF_M27", "DCAC_JTF_Laserdesignator", "Throw", "Put"};
        magazines[] = {JTF_RIFLE_MAGAZINES, JTF_THROWABLES, "Laserbatteries"};
        respawnMagazines[] = {JTF_RIFLE_MAGAZINES, JTF_THROWABLES, "Laserbatteries"};
    };

    class rhsusf_m1a2sep2wd_usarmy;
    class rhsusf_m1a2sep2d_usarmy;
    class RHS_M2A3_BUSKI_wd;
    class RHS_M2A3_BUSKI;
    class rhsusf_stryker_m1126_m2_wd;
    class rhsusf_stryker_m1126_m2_d;
    class UK3CB_B_LAV25_US_WDL;
    class UK3CB_B_LAV25_US_DES;
    class UK3CB_B_AAV_US_WDL;
    class UK3CB_B_AAV_US_DES;

    class DCAC_JTF_Army_Abrams: rhsusf_m1a2sep2wd_usarmy {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Army";
        crew = "rhsusf_army_ocp_crewman";
        typicalCargo[] = {"DCAC_JTF_Army_Rifleman"};
    };

    class DCAC_JTF_Army_Abrams_Arid: rhsusf_m1a2sep2d_usarmy {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Army";
        crew = "rhsusf_army_ocp_crewman";
        typicalCargo[] = {"DCAC_JTF_Army_Rifleman"};
    };

    class DCAC_JTF_Army_Bradley: RHS_M2A3_BUSKI_wd {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Army";
        crew = "rhsusf_army_ocp_crewman";
        typicalCargo[] = {"DCAC_JTF_Army_Rifleman"};
    };

    class DCAC_JTF_Army_Bradley_Arid: RHS_M2A3_BUSKI {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Army";
        crew = "rhsusf_army_ocp_crewman";
        typicalCargo[] = {"DCAC_JTF_Army_Rifleman"};
    };

    class DCAC_JTF_Army_StrykerICV: rhsusf_stryker_m1126_m2_wd {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Army";
        crew = "rhsusf_army_ocp_crewman";
        typicalCargo[] = {"DCAC_JTF_Army_Rifleman"};
        textureList[] = {"Olive", 1};
    };

    class DCAC_JTF_Army_StrykerICV_Arid: rhsusf_stryker_m1126_m2_d {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Army";
        crew = "rhsusf_army_ocp_crewman";
        typicalCargo[] = {"DCAC_JTF_Army_Rifleman"};
        textureList[] = {"Tan", 1};
    };

    class DCAC_JTF_Marines_LAV25: UK3CB_B_LAV25_US_WDL {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Marines";
        crew = "rhsusf_usmc_marpat_wd_crewman";
        typicalCargo[] = {"DCAC_JTF_Marines_Rifleman"};
        textureList[] = {"WDL", 1};
    };

    class DCAC_JTF_Marines_LAV25_Arid: UK3CB_B_LAV25_US_DES {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Marines";
        crew = "rhsusf_usmc_marpat_wd_crewman";
        typicalCargo[] = {"DCAC_JTF_Marines_Rifleman"};
    };

    class DCAC_JTF_Marines_AAV: UK3CB_B_AAV_US_WDL {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Marines";
        crew = "rhsusf_usmc_marpat_wd_crewman";
        typicalCargo[] = {"DCAC_JTF_Marines_Rifleman"};
        textureList[] = {"WDL", 1};
    };

    class DCAC_JTF_Marines_AAV_Arid: UK3CB_B_AAV_US_DES {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Marines";
        crew = "rhsusf_usmc_marpat_wd_crewman";
        typicalCargo[] = {"DCAC_JTF_Marines_Rifleman"};
    };
};

class CfgGroups {
    class West {

        class DCAC_JTF_Army {
            name = "Annihilation: U.S. Army";
            class Infantry {
                name = "Infantry";
                class DCAC_JTF_Army_FireTeam {
                    name = "Army Fire Team";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    class Unit0 {
                        side = 1;
                        vehicle = "DCAC_JTF_Army_Leader";
                        rank = "CORPORAL";
                        position[] = {0, 0, 0};
                    };
                    class Unit1 {
                        side = 1;
                        vehicle = "DCAC_JTF_Army_Grenadier";
                        rank = "PRIVATE";
                        position[] = {3, -3, 0};
                    };
                    class Unit2 {
                        side = 1;
                        vehicle = "DCAC_JTF_Army_AutomaticRifleman";
                        rank = "PRIVATE";
                        position[] = {-3, -3, 0};
                    };
                    class Unit3 {
                        side = 1;
                        vehicle = "DCAC_JTF_Army_Rifleman";
                        rank = "PRIVATE";
                        position[] = {0, -6, 0};
                    };
                };
            };

            class Armored {
                name = "Armor";
                class DCAC_JTF_Army_TankSection {
                    name = "Army Abrams Section";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Army_Abrams","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Army_Abrams","CORPORAL",14,-14);
                };

                class DCAC_JTF_Army_TankSection_Arid {
                    name = "Army Abrams Section (Arid)";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Army_Abrams_Arid","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Army_Abrams_Arid","CORPORAL",14,-14);
                };
            };

            class Mechanized {
                name = "Mechanized and Combined Arms";
                class DCAC_JTF_Army_BradleyTeam {
                    name = "Army Bradley Infantry Team";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Army_Bradley","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Army_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Army_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Army_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Army_Rifleman","PRIVATE",-3,-17);
                };

                class DCAC_JTF_Army_BradleyTeam_Arid {
                    name = "Army Bradley Infantry Team (Arid)";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Army_Bradley_Arid","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Army_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Army_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Army_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Army_Rifleman","PRIVATE",-3,-17);
                };

                class DCAC_JTF_Army_StrykerTeam {
                    name = "Army Stryker Infantry Team";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Army_StrykerICV","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Army_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Army_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Army_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Army_Rifleman","PRIVATE",-3,-17);
                };

                class DCAC_JTF_Army_StrykerTeam_Arid {
                    name = "Army Stryker Infantry Team (Arid)";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Army_StrykerICV_Arid","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Army_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Army_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Army_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Army_Rifleman","PRIVATE",-3,-17);
                };

                class DCAC_JTF_Army_CombinedArmsTeam {
                    name = "Army Combined Arms Team";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Army_Abrams","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Army_Bradley","CORPORAL",14,-14);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Army_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Army_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Army_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit5,"DCAC_JTF_Army_Rifleman","PRIVATE",-3,-17);
                    JTF_MEMBER(Unit6,"DCAC_JTF_Army_Medic","PRIVATE",0,-17);
                    JTF_MEMBER(Unit7,"DCAC_JTF_Army_Engineer","PRIVATE",3,-17);
                };

                class DCAC_JTF_Army_CombinedArmsTeam_Arid {
                    name = "Army Combined Arms Team (Arid)";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Army_Abrams_Arid","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Army_Bradley_Arid","CORPORAL",14,-14);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Army_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Army_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Army_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit5,"DCAC_JTF_Army_Rifleman","PRIVATE",-3,-17);
                    JTF_MEMBER(Unit6,"DCAC_JTF_Army_Medic","PRIVATE",0,-17);
                    JTF_MEMBER(Unit7,"DCAC_JTF_Army_Engineer","PRIVATE",3,-17);
                };
            };
        };

        class DCAC_JTF_Marines {
            name = "Annihilation: U.S. Marines";
            class Infantry {
                name = "Infantry";
                class DCAC_JTF_Marines_FireTeam {
                    name = "Marine Fire Team";
                    side = 1;
                    faction = "DCAC_JTF_Marines";
                    class Unit0 {
                        side = 1;
                        vehicle = "DCAC_JTF_Marines_Leader";
                        rank = "CORPORAL";
                        position[] = {0, 0, 0};
                    };
                    class Unit1 {
                        side = 1;
                        vehicle = "DCAC_JTF_Marines_Grenadier";
                        rank = "PRIVATE";
                        position[] = {3, -3, 0};
                    };
                    class Unit2 {
                        side = 1;
                        vehicle = "DCAC_JTF_Marines_AutomaticRifleman";
                        rank = "PRIVATE";
                        position[] = {-3, -3, 0};
                    };
                    class Unit3 {
                        side = 1;
                        vehicle = "DCAC_JTF_Marines_Rifleman";
                        rank = "PRIVATE";
                        position[] = {0, -6, 0};
                    };
                };
            };

            class Armored {
                name = "Armor";
                class DCAC_JTF_Marines_LAVSection {
                    name = "Marine LAV-25 Section";
                    side = 1;
                    faction = "DCAC_JTF_Marines";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Marines_LAV25","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Marines_LAV25","CORPORAL",14,-14);
                };

                class DCAC_JTF_Marines_LAVSection_Arid {
                    name = "Marine LAV-25 Section (Arid)";
                    side = 1;
                    faction = "DCAC_JTF_Marines";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Marines_LAV25_Arid","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Marines_LAV25_Arid","CORPORAL",14,-14);
                };
            };

            class Mechanized {
                name = "Mechanized and Combined Arms";
                class DCAC_JTF_Marines_AAVTeam {
                    name = "Marine Amphibious Infantry Team";
                    side = 1;
                    faction = "DCAC_JTF_Marines";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Marines_AAV","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Marines_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Marines_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Marines_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Marines_Rifleman","PRIVATE",-3,-17);
                };

                class DCAC_JTF_Marines_AAVTeam_Arid {
                    name = "Marine Amphibious Infantry Team (Arid)";
                    side = 1;
                    faction = "DCAC_JTF_Marines";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Marines_AAV_Arid","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Marines_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Marines_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Marines_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Marines_Rifleman","PRIVATE",-3,-17);
                };

                class DCAC_JTF_Marines_CombinedArmsTeam {
                    name = "Marine Combined Arms Team";
                    side = 1;
                    faction = "DCAC_JTF_Marines";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Marines_LAV25","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Marines_AAV","CORPORAL",14,-14);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Marines_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Marines_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Marines_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit5,"DCAC_JTF_Marines_Rifleman","PRIVATE",-3,-17);
                    JTF_MEMBER(Unit6,"DCAC_JTF_Marines_Medic","PRIVATE",0,-17);
                    JTF_MEMBER(Unit7,"DCAC_JTF_Marines_Engineer","PRIVATE",3,-17);
                };

                class DCAC_JTF_Marines_CombinedArmsTeam_Arid {
                    name = "Marine Combined Arms Team (Arid)";
                    side = 1;
                    faction = "DCAC_JTF_Marines";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Marines_LAV25_Arid","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Marines_AAV_Arid","CORPORAL",14,-14);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Marines_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Marines_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Marines_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit5,"DCAC_JTF_Marines_Rifleman","PRIVATE",-3,-17);
                    JTF_MEMBER(Unit6,"DCAC_JTF_Marines_Medic","PRIVATE",0,-17);
                    JTF_MEMBER(Unit7,"DCAC_JTF_Marines_Engineer","PRIVATE",3,-17);
                };
            };
        };
    };
};
