# Player-placed main operating base

Design for [#11](https://github.com/Bigg-ie/annihilation-dcac/issues/11). This first layout is a game-space specification. Its dimensions and placement thresholds need an Arma editor fit test before the template is used in a campaign.

## Standard MOB layout

Use a **360 x 280 m** starting footprint for the editor fit test. That gives the MOB 100,800 square meters (10.08 hectares), about 5.25 times the area of the original 160 x 120 m service core. The rectangle includes the air-defense area. Use the center as the placement anchor. In the unrotated layout, local right is east and local forward is north. Rotating the preview turns the footprint and all template points together.

| Area | Local center in meters (right, forward) | Reserved area | Arma function |
| --- | ---: | ---: | --- |
| HQ and briefing | (-116, +65) | 70 x 50 m | Camp entry, briefing and campaign command |
| Personnel staging | (-116, -34) | 70 x 60 m | Respawn, role selection and equipment access |
| Open staging yard | (-116, -100) | 60 x 45 m | Space for groups and vehicles to assemble |
| Ground vehicle yard | (+22, -55) | 75 x 80 m | Virtual garage, vehicle spawning, return and maneuvering |
| Administration and logistics | (+20, +65) | 70 x 52 m | Campaign stock, resupply and logistics services |
| Helicopter pad | (+21, +16) | 42 x 42 m | Required rotary-wing spawn and pickup zone |
| Air-defense area | (+130, 0) | 100 x 220 m | Reserved space for the chosen faction's defense assets. Validate the maximum asset count in Arma. |
| Central access lane | (-50, -15) | 22 x 230 m | Links the southern entrance to the interior and vehicle yard |

The south entrance sits at (-50, -140). Keep corridors between zones open, and use the open areas for travel and staging so the base can stay sparse. Keep fixed-wing aircraft at airports with virtual garage spawns.

Validate the full rectangle against campaign territory and terrain obstructions. Sample slope and local elevation variation at each service area and along connected access lanes. Margins without structures can follow gradual grade changes. The placement preview should show the reason a service area or route fails. Before locking the template dimensions, confirm more than one viable site in the planned starting region on each test terrain and verify that the virtual garage and helipad can service their intended vehicles.

## Faction air defense

Treat these as Arma campaign presets. The U.S. preset has **two C-RAM positions and two to four SAM pairs**. Each pair has one launcher and one radar. Start with two pairs and reserve space for a third and fourth so later upgrades fit the chosen site. Each radar and launcher has its own campaign record for availability, damage and ammunition where applicable. Confirm actual data-link behavior in the engine. Pairing the assets in the campaign inventory alone does not prove exclusive radar-to-launcher behavior.

| Profile | Arma assets for the first test | Optional or faction-specific assets |
| --- | --- | --- |
| U.S. | Two Praetorian 1C guns (`B_AAA_System_01_F`) as point-defense stand-ins. Two MIM-145 Defender launcher and AN/MPQ-105 radar pairs (`B_SAM_System_03_F`, `B_Radar_System_01_F`) as Patriot stand-ins. | Installed ITC Land Systems includes `itc_land_cram_praetorian2`, a candidate for actual in-game rocket, artillery and mortar interception. Keep that capability conditional on a dedicated test. |
| Russian | Vanilla S-750 Rhea and R-750 Cronus (`O_SAM_System_04_F`, `O_Radar_System_02_F`) for long-range defense. | Installed RHS AFRF has the Shilka (`rhs_zsu234_aa`) as a candidate for local anti-aircraft defense. Mayess's standalone S-300 is an optional Workshop candidate that has not been tested here. |
| PLA | Use the Rhea and Cronus pair as the vanilla fallback for a long-range site. | Installed VME PLA contains HQ-7 (`VME_PLA_HQ7`), HQ-64 (`VME_PLA_HQ64`) and PGZ-07 (`VME_PLA_PGZ07`) candidates for faction-specific local defense. No paired HQ-9 equivalent was verified in the inspected packs. |

Start the integration with assets whose classes exist in the current modset. A faction preset can substitute optional assets without making the rest of the campaign depend on those packs. Keep the difference between air-target defense and projectile interception visible in test results. [Arma Jets systems](https://arma3.com/dlc/jets) · [ITC CIWS documentation](https://github-wiki-see.page/m/itc-addons/ITC_Land_Systems/wiki/CIWS-System) · [VME PLA](https://steamcommunity.com/workshop/filedetails/?id=1562282342) · [Standalone S-300](https://steamcommunity.com/sharedfiles/filedetails/?id=3709880007)

## OPFOR starting region

For a fresh campaign, the dedicated server finds scenario-approved OPFOR starting regions with at least one valid position and heading for that faction's complete MOB layout. Exclude regions reserved for BLUFOR or otherwise unavailable under the scenario's opening control rules. Apply the same footprint, slope, obstruction and access checks used for the player's base.

Select uniformly from the viable **regions**, then select a valid site and heading within the chosen region. Selecting the region first gives each viable region equal odds regardless of its size or how many candidate sites it contains. Use the campaign's setup seed for repeatable retries. Save the selected region ID, site ID, position and heading with the opening campaign state. A new Alpha or Bravo campaign gets its own draw and can draw the same region by chance. Restarting a saved campaign restores its draw and placement.

If a scenario has no viable OPFOR region, keep setup pending and log which checks ruled out the candidates. Keep the OPFOR selection server-side and expose it to BLUFOR only through the campaign's normal intelligence rules.

## Placement in a new campaign

1. Show the setup player the map and highlight BLUFOR's eligible starting territory. Determine eligibility on the server from the campaign's starting regions. Keep the full footprint inside the territory so a site cannot borrow space across the boundary.
2. Let the player choose a point and open a local free-camera preview. Show the MOB footprint, important service zones and entrance. The player can reposition the base or set its heading before confirming.
3. Give the player a specific reason when a preview fails. Check the footprint at the chosen rotation for sufficient clear area, water, existing structures and protected site boundaries. Sample terrain across the footprint and check each service zone's slope and elevation variation. Use tighter tolerances at vehicle spawn positions and the helicopter pad. Check the entrance and vehicle exit for obstructions. Tune limits in Arma with usable and unusable examples on both test terrains.
4. On confirmation, rerun placement checks on the server. Commit one MOB per campaign side, checkpoint its stable site ID, template revision, anchor and heading, and create its objects once. Leave the player in setup if placement or the initial checkpoint fails. The preview camera is client-local. Restrict its preview area to the eligible starting region so setup does not reveal other territory.
5. On load, reconstruct the base from the saved placement and apply existing campaign state. Altis Alpha and Bravo can choose different sites or headings even when they share the same terrain discovery cache. Existing campaigns with a fixed MOB keep that site until an explicit migration is designed.

## Optional relocation

Treat relocation as a later campaign operation. Show the price before confirmation and apply a substantial one-time war-budget cost only after validating the replacement site. Keep the old MOB active until the new site is ready. Transfer the MOB's campaign state once and checkpoint the handover to prevent duplicate structures, inventories or charges on retry. Leave the price and any downtime to economy playtesting.

## Acceptance

- With multiple OPFOR regions, exclude a region where the complete MOB cannot fit. Check that fresh seeds can choose different viable regions and that restarting the same slot restores its chosen region and site. Verify that zero viable regions leaves setup pending.
- On a fresh slot, reject an out-of-region footprint, steep ground, a partly obstructed site and a blocked vehicle exit. Rotate an otherwise suitable layout and confirm that the entrance, markers, garage spawns, helipad and air-defense area rotate with it. Reject a valid service core when its air-defense area falls outside the region or intersects an obstruction.
- Place one MOB, restart the dedicated server and recover the same position and heading with one set of base objects. Open the other named slot and confirm it can establish its own MOB.
- On a dedicated server, spawn the two U.S. launcher/radar pairs and both gun positions, then verify their state and ammunition survive reload. Exercise target acquisition through the selected radar classes and test projectile interception separately when an optional C-RAM implementation is enabled.
- For relocation, verify that an invalid or unaffordable proposal preserves the existing base. A successful operation moves the base and charges the budget exactly once after a retry or restart.
