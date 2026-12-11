# U.S. JTF static weapons

This roster covers emplaced and crew-served assets for [#15](https://github.com/Bigg-ie/annihilation-dcac/issues/15). Vehicle-mounted weapons stay with their vehicle entries. A weapon can appear in more than one scenario role without creating a second inventory item. The campaign decides which weapons are available at an outpost, base, or artillery position.

| Weapon | In-game role | Provider and representative classes |
| --- | --- | --- |
| **M240 with Elcan** | Medium machine gun for a tripod position or a small encampment. Low and high tripod variants share a weapon family. | 3CB Factions Army `UK3CB_B_Static_M240_Elcan_Low_US_W`, `UK3CB_B_Static_M240_Elcan_High_US_W`; Marine `UK3CB_B_Static_M240_Elcan_Low_USMC_W`, `UK3CB_B_Static_M240_Elcan_High_USMC_W`. |
| **M2 .50 cal** | Heavy machine gun for a crewed defensive position. Standard tripod and mini-tripod variants. | RHS Army `RHS_M2StaticMG_WD`, `RHS_M2StaticMG_MiniTripod_WD`; Marine `RHS_M2StaticMG_USMC_WD`, `RHS_M2StaticMG_MiniTripod_USMC_WD`. |
| **Mk 19** | Tripod-mounted automatic grenade launcher for a fixed infantry-support position. | RHS Army `RHS_MK19_TriPod_WD`; Marine `RHS_MK19_TriPod_USMC_WD`. |
| **TOW** | Crewed fixed anti-armor launcher. | RHS Army `RHS_TOW_TriPod_WD`; Marine/TOW-equipped scenario `RHS_TOW_TriPod_USMC_WD`. |
| **Stinger AA pod** | Crewed short-range air defense. | RHS Army `RHS_Stinger_AA_pod_WD`; Marine/Stinger-equipped scenario `RHS_Stinger_AA_pod_USMC_WD`. |
| **M252 81 mm** | Baseline mortar for Army and Marine indirect-fire support. | RHS `RHS_M252_WD`, `RHS_M252_USMC_WD`; `rhs_12Rnd_m821_HE` for HE and `8Rnd_82mm_Mo_Smoke_white` for smoke. Verify live smoke firing in the mission. |
| **M120 120 mm** | Optional heavy mortar, normally crewed by AI. | Global Mobilization. Verify the selected class and AI firing in the enabled preset. Test player access and joining with compatibility data separately. |
| **M224 60 mm** | Optional light mortar candidate. | [M224 60mm Mortar (ACE)](https://steamcommunity.com/workshop/filedetails/?id=2472780935). Keep disabled pending assembly, AI crew, and RHS damage tests. |
| **M119 105 mm** | Emplaced field artillery. | RHS `RHS_M119_WD` with a desert variant. Expose towing only after verifying it in the implemented logistics system. |
| **SAM and radar** | Long-range site air defense and detection. | Base game `B_SAM_System_03_F` and `B_Radar_System_01_F`. These cover the role while an exact Patriot provider remains open. |
| **Fixed AAA and optional C-RAM** | Base perimeter or point defense. | Base game `B_AAA_System_01_F`; optional Drongos Artillery `DRA_CRAM_01` and `DRA_Radar_01_F`. Test engagement behavior and building clearance before authoring deployment sites. |
| **Shipboard defenses** | Short-range missile and gun defense for naval assets. | Base-game Mk-49 Spartan `B_SAM_System_01_F`, Mk-21 Centurion `B_SAM_System_02_F` and Praetorian `B_AAA_System_01_F`. Carrier integration belongs to [#47](https://github.com/Bigg-ie/annihilation-dcac/issues/47). |

The Army and Marine classes are in-game provider choices. Scenario authors can select supported emplacements without treating every variant as standard issue. Maintain a separate placement path for small player-built encampments. Large air-defense installations and field artillery use campaign placement and logistics.

## Verification

The isolated Windows dedicated server loaded CBA, RHS, ACE, 3CB Factions, and Drongos Artillery. The RPT reported `16:15:21 "[DCAC INV DONE] checked=26 missing=0"` in `jtf-statics-final-expanded-379176/arma3server_x64_2026-12-10_16-14-49.rpt`. All 26 sampled classes resolved at public scope. The earlier pass found that the generic 3CB M240 classes have hidden scope. The table uses the public Army and Marine variants instead. The check covered config availability. Live firing, assembly, towing, and GM M120 and Workshop M224 remain outside this run.

Before enabling a static in the JTF, verify that the selected crew can use it, the ammunition matches, and packing or towing works where advertised. Test ACE crew-served assembly using the selected bags for portable weapons. Validate AI operation and resupply on the implemented campaign. Keep the exact **M777 155 mm** and **Patriot** as provider gaps if those specific platforms are selected. The M119 covers the towed-artillery role.
