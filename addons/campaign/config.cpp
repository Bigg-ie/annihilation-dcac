class CfgPatches {
    class DCAC_Campaign {
        requiredVersion = 2.10;
        requiredAddons[] = {"A3_Characters_F_BLUFOR", "A3_Map_Altis"};
        units[] = {};
        weapons[] = {};
    };
};

class CfgFunctions {
    class DCAC {
        class Campaign {
            file = "\z\dcac\addons\campaign\functions";
            class newAltisFront {};
            class scheduleMove {};
            class queueArrival {};
            class districtBudget {};
            class applyDistrictOrder {};
            class advanceCampaign {};
            class startWarMasters {};
            class reviewSide {};
            class initDistricts {};
            class districtReport {};
            class recordClaim {};
            class selectDistrictPlan {};
            class reviewDistricts {};
            class initSupport {};
            class reviewSupport {};
            class supportReport {};
            class supportBelief {};
            class tickFront {};
        };
    };
};

class CfgMissions {
    class MPMissions {
        class DCAC_Front {
            briefingName = "Annihilation - Altis campaign prototype";
            directory = "z\dcac\addons\campaign\missions\DCAC_Front.Altis";
        };
    };
};
