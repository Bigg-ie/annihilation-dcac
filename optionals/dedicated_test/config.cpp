class CfgPatches {
    class DCAC_DedicatedTest {
        requiredVersion = 2.10;
        requiredAddons[] = {"DCAC_Campaign"};
        units[] = {};
        weapons[] = {};
    };
};

class CfgFunctions {
    class DCAC_Test {
        class Dedicated {
            file = "\z\dcac\addons\dedicated_test";
            class checkServer { postInit = 1; };
            class checkCampaign {};
            class checkWarMasters {};
            class checkSupport {};
            class checkDistricts {};
            class checkReservations {};
            class checkCommand {};
            class checkEngagement {};
            class checkSlots {};
            class checkDistrictSlot {};
            class checkTerrainSlot {};
            class checkJTFDeployment {};
            class checkJTFDriving {};
            class checkSurvey {};
        };
    };
};
