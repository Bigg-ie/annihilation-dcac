# Campaign design

## Campaign foundations

- BLUFOR defaults to a U.S. joint force with Army and Marine ground formations and Air Force aviation and logistics. AFRF and PLA are the initial OPFOR choices. The author's existing A3UE rosters are inputs to review. The SOF template contributes gear assignments.
- Both sides start with substantial forces. Casualties, equipment losses, transport times and replacement queues matter over successive sessions. Depots, factories, resources and civilian locations give each side reasons to contest territory.
- The dedicated server owns the campaign state. Off-screen formations remain active as data. An engagement has a single authority while it transitions into or out of live Arma simulation.
- War Masters act on their own side's intelligence. Recon teams and UAVs produce dated reports. Local air defenses can respond to CAS. Strategic air defense is tied to defended objectives.
- Each supported terrain has one bundled scenario. The host can create multiple named campaigns on the same map. The last human leaving freezes campaign time. Role, formations, orders, building stages, and remaining timers persist.
- Primary playtest audience is one player and two to four friends, typically on the same mission with optional player-flown CAS.

## Player-facing systems

| System | Design intent |
| --- | --- |
| Roles | Line infantry with specialties, SOF, pilot, and commander support different ways into the same campaign. |
| Rescue and return | A human or AI medic can perform a dependable ACE-compatible revive while minor wounds persist. Find or spawn a responder. Give Up stays available throughout incapacitation. Respawn at a friendly location, rejoin by transport, or take another mission. |
| Transport | A separate coordinator has world knowledge to select suitable rides and insertion points. Reserve available vehicles when a battle begins. Dispatch an empty ride if reinforcements are unavailable. |
| Player-called support | Use campaign-owned artillery and air support. Offer artillery system and ammunition selection, map and in-world designation, and player or AI delivery. |
| Aviation and recon | Allow optional CAP at sortie selection. Recon can designate a target for a player or AI aircraft and can hold or abort the strike. Aircraft and local defenses draw on campaign assets. |
| Civilian reputation | All civilian buildings can count. A worsening structural model triggers a possible building penalty. Use distance to approximate attribution for soldier and aircraft incidents. Unattributed damage still creates a reconstruction need. |
| Reconstruction and aid | Repair progress persists. Restored facilities recover capability and civilian repairs earn local goodwill. Optional humanitarian crises can arise independently of combat. |

## Open decisions

- Shared command is under consideration. Prototype player priorities, AI control of unassigned forces and handoff behavior before setting a default.
- Formation morale, deployment limits and surrender behavior are tentative.
- Set victory and town-capture thresholds through design and playtesting.
- Choose physical save storage after comparing native server-profile storage with a server-side file extension for a mod-owned directory.
- Confirm additional dependencies and roster gaps after the faction templates are available.
