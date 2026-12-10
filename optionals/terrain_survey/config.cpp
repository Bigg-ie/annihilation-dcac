class CfgPatches {
    class DCAC_TerrainSurvey {
        requiredVersion = 2.10;
        requiredAddons[] = {"A3_Data_F"};
        units[] = {};
        weapons[] = {};
    };
};

class CfgFunctions {
    class DCAC_Survey {
        class Terrain {
            file = "\z\dcac\addons\terrain_survey";
            class start { postInit = 1; };
            class inventory {};
            class readRunways {};
            class readTowns {};
            class reconcileSettlements {};
            class installationSite {};
            class findInstallations {};
            class mergeInstallationFuel {};
            class mergeTownFuel {};
            class attachJbadEvidence {};
            class classify {};
            class findIndustrialParks {};
            class showMarkers {};
        };
    };
};
