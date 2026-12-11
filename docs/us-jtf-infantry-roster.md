# U.S. JTF conventional infantry arsenal

This pass maps conventional Army and Marine infantry equipment for [#15](https://github.com/Bigg-ie/annihilation-dcac/issues/15). The starter equipment uses RHS and ACE with Arma's standard navigation items. SOF loadouts are deferred. The labels below describe Annihilation role kits. Each scenario can select a period and equipment set.

## Carried weapons by role

| Role | Army starting point | Marine starting point |
| --- | --- | --- |
| Rifleman | **M4A1** (`rhs_weap_m4a1`) with Aimpoint CompM4. | **M27 IAR** (`rhs_weap_m27iar`) with USMC ACOG. Keep the M4A1 available as a carbine option. |
| Fire-team and squad leaders | Same rifle family as the team, with radio and navigation equipment. | M27 or M4A1, with radio and observation equipment. |
| Grenadier | **M4A1 + M320** (`rhs_weap_m4a1_m320`). M203 (`rhs_weap_m4a1_m203`) is a scenario variant. | M27 with standalone **M320** (`rhs_weap_M320`) as a candidate kit. Verify both weapons can be carried and operated together. The M4A1/M203 provides an alternate configuration. |
| Automatic rifleman | **M249 SAW** (`rhs_weap_m249_pip_S`). | **M27 IAR** with the autorifleman kit. The M249 is available for scenarios that call for it. |
| Machine-gun team | **M240B** (`rhs_weap_m240B`) and an assistant rifleman. | **M240G** (`rhs_weap_m240G`) and an assistant rifleman. |
| Designated marksman | **SR-25** (`rhs_weap_sr25`) with the M8541 3–12× scope and RHS Harris bipod. | SR-25 with the same optic and bipod as the initial marksman kit. Keep the **M14 EBR** (`rhs_weap_m14ebrri`) with the RHS Harris bipod as a scenario alternative. |
| Conventional sniper | **M2010 ESR** (`rhs_weap_XM2010`) with Nightforce optic. | Use the campaign's conventional specialist pool when assigned. A separate Marine sniper kit can be selected later. |
| Rifleman with light AT | **M136 AT4** (`rhs_weap_M136`) with the standard rifle. | Same starter option. |
| Dedicated AT and AA | **FGM-148 Javelin**, **M3 MAAWS**, and **FIM-92 Stinger** as specialist support roles. | Same equipment pool where the scenario assigns it. Keep these separate from every squad's standard kit. |
| Medic, corpsman, engineer, RTO | Standard rifle or carbine. Change role equipment and traits with the assignment. | Carbine or standard rifle. Use the Navy corpsman role for Marine medical support and a separate kit for engineers and RTOs. |
| Sidearm | **M9** (`rhsusf_weap_m9`) where the selected role needs it. | Same baseline sidearm option. |

For the baseline, keep the equipment pool provider-backed and small. The installed SIG MCX Spear and XM250 Workshop packs are modernization candidates for a later decision. Neither is required to run these starter roles.

## Magazine and attachment mappings

| Family | Selected inventory items |
| --- | --- |
| M4A1 and M27 | Shared M855A1 STANAG `rhs_mag_30Rnd_556x45_M855A1_Stanag`. M4A1 with `rhsusf_acc_compm4` and M27 with `rhsusf_acc_ACOG_USMC`. The M4A1 also accepts the AN/PEQ-15 `rhsusf_acc_anpeq15`. |
| 40 mm | RHS `rhs_mag_M441_HE` is present. Verify the selected M203 and M320 muzzle can load and fire the selected ammunition before finalizing grenadier kits. |
| M249 and M240 | SAW pouch `rhsusf_200Rnd_556x45_soft_pouch`; shared M240 belt `rhsusf_100Rnd_762x51_m80a1epr`. |
| Precision rifles | SR-25 `rhsusf_20Rnd_762x51_SR25_m118_special_Mag` and `rhsusf_acc_M8541`; M14 EBR `rhsusf_20Rnd_762x51_m118_special_Mag`; M2010 `rhsusf_5Rnd_300winmag_xm2010` and `rhsusf_acc_nxs_3515x50f1_md`. Both DMRs accept the standard RHS Harris bipod (`rhsusf_acc_harris_bipod`). Make it part of each issued DMR kit. |
| Launchers | M3 MAAWS `rhs_mag_maaws_HEAT`; Javelin `rhs_fgm148_magazine_AT`; Stinger `rhs_fim92_mag`. Treat the AT4 as a disposable launcher when the selected preset handles it that way. |
| Sidearm and throwables | M9 `rhsusf_mag_15Rnd_9x19_FMJ`, M67 `rhs_mag_m67`, white smoke `SmokeShell`, and M18 colored smoke such as `rhs_mag_m18_green`. |

## SR-25 optics

The **M8541 3–12×** (`rhsusf_acc_M8541`) is the default for the conventional Army and Marine SR-25. The same dedicated-server preset confirmed four other choices for scenario-specific kits.

| Optic | Class |
| --- | --- |
| M150 RCO 4× | `rhsusf_acc_ACOG` |
| Nightforce NXS 3.5–15×50 F1 | `rhsusf_acc_nxs_3515x50f1_md` |
| M8541A SSDS | `rhsusf_acc_premier` |
| Leupold Mk 4 ER/T 6.5–20× M5 | `rhsusf_acc_LEUPOLDMK4_2` |

The optic check confirmed all five classes and their SR-25 compatibility in `jtf-dmr-optic-expanded-516d4c/arma3server_x64_2026-12-10_16-37-58.rpt`. Verify the selected scope and bipod are both mounted when the kit spawns.

## Clothing and protection

| Slot | Army | Marines |
| --- | --- | --- |
| Uniform | OCP combat uniform (`rhs_uniform_cu_ocp`). | Woodland MARPAT/FROG (`rhs_uniform_FROG01_wd`) or desert MARPAT/FROG (`rhs_uniform_FROG01_d`), according to the scenario. |
| Helmet | OCP ACH (`rhsusf_ach_helmet_ocp`). Use the headset version (`rhsusf_ach_helmet_headset_ocp`) for leader and radio kits that call for it. | MARPAT-covered LWH in woodland (`rhsusf_lwh_helmet_marpatwd`) or desert (`rhsusf_lwh_helmet_marpatd`). |
| Armor and load carriage | SPCS variants for rifleman, squad leader, grenadier, SAW gunner, machine gunner and medic. The `rhsusf_spcs_ocp_` suffixes are `rifleman`, `squadleader`, `grenadier`, `saw`, `machinegunner` and `medic`. | MBAV variants. Use `rhsusf_mbav_rifleman`, `rhsusf_mbav_grenadier`, `rhsusf_mbav_mg`, and `rhsusf_mbav_medic` for the respective role kits. |
| Backpack | OCP Eagle A-III (`rhsusf_assault_eagleaiii_ocp`). | Coyote Eagle A-III (`rhsusf_assault_eagleaiii_coy`). |
| Eye and ear protection | RHS clear or dark eye protection (`rhs_googles_clear`, `rhs_googles_black`) and ACE earplugs (`ACE_EarPlugs`). | Same eye and ear protection pool. |

Use the empty backpack class and issue its contents explicitly. Give small packs or extra storage to roles according to their issued equipment. Helmet, armor, eyewear, and load capacity are separate checks when spawning the kit.

## Gear by role

| Role | Equipment |
| --- | --- |
| All infantry | Map, compass, watch, and radio (`ItemMap`, `ItemCompass`, `ItemWatch`, `ItemRadio`). Individual ACE dressings, packing bandages, and tourniquet (`ACE_fieldDressing`, `ACE_packingBandage`, `ACE_tourniquet`). |
| Team and squad leadership | Add navigation and observation as the scenario needs them. `ItemGPS`, `ACE_MapTools`, and M24 binoculars (`rhsusf_bino_m24`) are available. |
| Radio operator | RHS AN/PRC-152 (`rhsusf_radio_anprc152`) is a candidate radio item. Keep the baseline radio independent of a radio add-on. Validate channel and long-range features separately if the scenario selects TFAR. |
| All standard Army and Marine infantry | Issue RHS AN/PVS-15 (`rhsusf_ANPVS_15`) with every standard kit and link it to the NVG slot. |
| Medic and corpsman | Carry the common supplies plus a larger treatment kit. ACE medical configuration governs access to morphine, epinephrine, saline, and surgical equipment (`ACE_morphine`, `ACE_epinephrine`, `ACE_salineIV_500`, `ACE_surgicalKit`). Test the medic trait and server medical settings in-game. |
| Engineer and EOD | Select `ToolKit`, `MineDetector`, `ACE_EntrenchingTool`, and `ACE_DefusalKit` according to supported campaign tasks. |
| Designated marksman | Assign `ACE_RangeCard` where it fits the role. Keep the selected DMR optic and bipod in the weapon configuration. |
| Observer | Binoculars or a rangefinder. A designated observer may carry the proposed JTF designator `DCAC_JTF_Laserdesignator` and `Laserbatteries`. The class provides normal, night-vision, and thermal modes. |

The installed RHS and ACE preset resolves the PVS-15 at public scope. The baseline `Laserdesignator` reports `Normal` and `NVG` in its active vision-mode list. Its separate thermal palette field does not enable a thermal mode. [PR #48](https://github.com/Bigg-ie/annihilation-dcac/pull/48) adds a JTF-specific class. The dedicated server verified all three configured modes and its inherited laser and battery settings with and without ACE. Verify cycling modes, laser designation and battery behavior in a signed-in client before issuing the item to an observer. RPT `jtf-nods-expanded-13dd4f/arma3server_x64_2026-12-10_16-45-34.rpt`.

Keep exact item counts and specialist authorizations with the scenario and verify the intended contents fit the selected uniform, vest, and backpack. Aircrew and SOF gear remain separate roster passes.

The isolated RHS, CBA, and ACE gear probe resolved all 46 selected classes at public scope. RPT `jtf-gear-expanded-db71e5/arma3server_x64_2026-12-10_16-40-03.rpt` reported `16:40:11 "[DCAC INV DONE] checked=46 missing=0"`. This verifies config availability. Full kit application, storage, and role behavior still need an in-mission test.

## Verification

The isolated Windows dedicated server ran RHS, CBA and ACE. The RPT `jtf-infantry-expanded-5fcb65/arma3server_x64_2026-12-10_16-19-57.rpt` reported `16:20:04 "[DCAC INV DONE] checked=62 missing=0"`. All 12 sampled weapon and magazine pairings passed. Five of six sampled attachment pairings passed. The SR-25/Harris swivel bipod was the exception because the probe used `rhsusf_acc_harris_swivel`. The follow-up server listed `rhs_acc_harris_swivel` and the standard `rhsusf_acc_harris_bipod` as compatible with both the SR-25 and M14 EBR. The standard Harris is the selected default. Follow-up RPT `jtf-dmr-expanded-5aed22/arma3server_x64_2026-12-10_16-33-05.rpt`.

Before issuing these kits in a campaign, spawn each role, load and fire its primary and secondary systems, check assigned traits and storage capacity, and verify the resupply crate uses the identical equipment classes. A muzzle-specific check is still needed for the grenadier kits.
