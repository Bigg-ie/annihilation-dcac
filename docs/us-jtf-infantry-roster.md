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

## Clothing and role equipment

| Kit layer | Army | Marines |
| --- | --- | --- |
| Uniform and protection | OCP uniform `rhs_uniform_cu_ocp`, ACH `rhsusf_ach_helmet_ocp`, rifleman or medic SPCS `rhsusf_spcs_ocp_rifleman` / `rhsusf_spcs_ocp_medic`. | Woodland MARPAT/FROG `rhs_uniform_FROG01_wd`, MARPAT-covered LWH `rhsusf_lwh_helmet_marpatwd`, and coyote-toned carrier candidates `rhsusf_mbav_rifleman` / `rhsusf_mbav_medic`. |
| Pack | Eagle A-III in OCP `rhsusf_assault_eagleaiii_ocp`. | Eagle A-III in coyote `rhsusf_assault_eagleaiii_coy`. |
| Common equipment | Map, compass, watch and radio. Assign GPS, M24 binoculars, AN/PVS-14 and weapon-mounted accessories by role and scenario. | Same common equipment pool. Keep appearance and assigned equipment role-specific. |
| Specialists | ACE individual medical supplies, an expanded medic kit, and engineer tools or detector where required. | ACE individual medical supplies, an expanded corpsman kit, and engineer tools or detector where required. |

Exact carried quantities, starting stock, radio add-ons and night equipment availability are scenario decisions. Build supply inventories around the selected magazine classes, so a role and its resupply use the same identifiers. Keep loaded magazines, spare ammunition, and specialist kits distinct when testing capacity.

## Verification

The isolated Windows dedicated server ran RHS, CBA and ACE. The RPT `jtf-infantry-expanded-5fcb65/arma3server_x64_2026-12-10_16-19-57.rpt` reported `16:20:04 "[DCAC INV DONE] checked=62 missing=0"`. All 12 sampled weapon and magazine pairings passed. Five of six sampled attachment pairings passed. The SR-25/Harris swivel bipod was the exception because the probe used `rhsusf_acc_harris_swivel`. The follow-up server listed `rhs_acc_harris_swivel` and the standard `rhsusf_acc_harris_bipod` as compatible with both the SR-25 and M14 EBR. The standard Harris is the selected default. Follow-up RPT `jtf-dmr-expanded-5aed22/arma3server_x64_2026-12-10_16-33-05.rpt`.

Before issuing these kits in a campaign, spawn each role, load and fire its primary and secondary systems, check assigned traits and storage capacity, and verify the resupply crate uses the identical equipment classes. A muzzle-specific check is still needed for the grenadier kits.
