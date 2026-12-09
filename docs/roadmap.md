# Development roadmap

## M1 — One persistent front on Altis

[Milestone tracker #1](https://github.com/Bigg-ie/annihilation-dcac/issues/1)

These work items are ordered by dependency. The minimal test map has one supply depot per side, reserves, and a contested town. This small fixture tests the simulation. The production campaign starts both armies with substantial means.

| Work item | Completion test |
| --- | --- |
| [1. Define campaign state and clock](https://github.com/Bigg-ie/annihilation-dcac/issues/2) | A new campaign records terrain, faction IDs, persistent location and formation IDs, ownership, stocks, reports and orders. Advancing the campaign clock moves scheduled events exactly once. |
| [2. Implement two War Masters](https://github.com/Bigg-ie/annihilation-dcac/issues/3) | Both sides can initiate, reinforce, hold, or withdraw on their own. Record the report, resources and reason behind each order. A change in supply or reserves can produce a counterattack without a scripted reversal. |
| [3. Build the command map and order interface](https://github.com/Bigg-ie/annihilation-dcac/issues/4) | A player sees friendly formations and dated enemy reports, issues an order, then hands command back. The same order persists and the formation has only one assignment. |
| [4. Connect virtual and live engagements](https://github.com/Bigg-ie/annihilation-dcac/issues/5) | A player joins an underway battle. Losses and positions survive leaving and re-entering the area. A pilot supporting the ground squad can turn back for another pass and see the same engagement. |
| [5. Add campaign selection, save and stasis](https://github.com/Bigg-ie/annihilation-dcac/issues/6) | Create two Altis campaigns in one bundled scenario. Change control in only one. Disconnect the last human, restart FASTER, and load each slot. Verify ownership, stock, order and timer isolation. |
| [6. Run the dedicated-server playtest](https://github.com/Bigg-ie/annihilation-dcac/issues/7) | Record build, preset, active AI, server frame times, handoff delays and save/load results with a ground group and one CAS pilot. |

## After the first front works

- Build out the terrain and the RHS-based U.S. joint faction, AFRF and PLA rosters. Inventory the author's A3UE templates first.
- Add player roles, reliable ACE rescue and redeployment, transport coordination, support requests, and reconnaissance missions.
- Connect building reconstruction, civilian reputation, and optional humanitarian events to the campaign state.
- Evaluate shared player/AI command during command-map testing. Morale remains a separate design experiment.
