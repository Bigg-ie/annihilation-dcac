# Annihilation — A Dynamic Combined Arms Campaign

An Arma 3 cooperative campaign for a dedicated server. Two well-equipped armies begin with territory, reserves, and supply networks. Each side has a War Master that can initiate operations, act on incomplete reports, and lose ground. Players can enter a battle in progress, fly support, or command BLUFOR.

## First milestone

On one Altis front, let both War Masters fight over a town while the server advances campaign time. A player can take over BLUFOR orders, join an engagement, and save the result. Restart the server in FASTER and resume the same front from a named campaign slot. The early test scenario can use vanilla units while the faction rosters are assembled.

[Development roadmap and acceptance tests](docs/roadmap.md) · [Campaign design and open decisions](docs/design.md)

## Terrain support

The current prototype bundles **Altis** and **Stratis**. Both have passed dedicated-server checks for loading locations, transport links and named save slots.

Custom terrain support is planned around verified structure models from vanilla Arma 3 and selected packs, starting with **CUP Terrains Core**, **RHS Terracore** and **JBAD**. Known models can suggest campaign sites during map setup. The terrain catalog is reviewed before a map is listed as supported. Annihilation uses the asset packs already required by the selected terrain.

[POI discovery rules and asset-pack research](docs/poi-discovery-research.md)

## Development workflow

[Faction doctrine research, Altis presets and acceptance cases](docs/faction-doctrine.md)

In **Two War Masters**, select **Activate two Altis districts** to run the campaign planner.
Each side must service two of Gravia, Athira and Telos using a single reserve and its own
reports and supply. The U.S. exercise favors keeping a second destination available,
the AFRF exercise favors continuity at Gravia, and the PLA exercise favors completing
a shared district milestone. Each order retains its plan revision and permitted successor
districts. See the server RPT entries tagged `[DCAC INTENT]` for the actual choices.
The observer map shows reserve movement. This exercise tracks district service separately
for each side. Battle resolution and territorial capture are tracked in issue #20.

Selecting a district reserves its supply and locks the formation. At the next
15-second campaign review the commander checks the reports, stock and readiness again.
A valid reservation dispatches once and arrives 30 occupied seconds later. A replacement
starts a fresh reservation interval. Releasing a reservation makes the stock available
again. The depot balance falls only when the formation departs.

In **BLUFOR command prototype**, the district option starts the west reserve idle.
Claiming command gives the player the next free assignment. Existing district orders
keep their formation, dispatch time and arrival queue. After handback the AI reviews
again at the next 15-second boundary. Alpha and Bravo retain each side's reports,
plan revision and depot reservations across restarts. A restarted server returns
command to the AI and resumes the saved campaign configuration.

Run the six Altis combinations, command and engagement modes, named-slot restart
cases and storage recovery against one signed package.
Use the existing release directory for a build that has already been packaged.

```powershell
.\tests\Run-VerificationSweep.ps1 -ServerExe 'E:\Arma 3 Server\arma3server_x64.exe' `
    -ModPath .\.hemttout\release -RunRoot ..\annihilation-smoke-runs
```

The sweep runs the observer and district planner with each of the three theater presets.
It uses one isolated loopback server at a time and records package hashes, each exact
engine result and its RPT path in `results.json`. Supply earlier RPT paths with
`-PriorRpt` to carry forward evidence from the same unchanged release directory.
The runner checks the build and loaded PBO paths in each RPT and requires the matching
scenario parameters and pass markers. It runs every remaining combination even if one fails.

Each dedicated run includes the campaign clock, War Master, support, district and
reservation regression suites. Client join, leave and map observation are separate
checks for an occupied server. Record them against the same build when a signed-in
client is available. Client-visible command-map and pilot behavior require a signed-in client.

Open one issue for a change players can observe or developers can verify. State the expected result and how to reproduce the test. Reference that issue in the pull request. For multiplayer changes, record the terrain, server preset, player count and actual dedicated-server result. Mark anything checked only in the editor accordingly.

## Run the Altis prototype

Build from the repository root with `hemtt build --no-bin` (tested with HEMTT 1.24). For a signed test package use `hemtt release --no-bin`. Load the resulting mod on the server and clients. In FASTER select the bundled `DCAC_Front.Altis` scenario, displayed as **Annihilation - Altis campaign prototype**. The five observer slots use vanilla Arma 3 equipment.

Join a BLUFOR observer slot and open the map. The default **Two War Masters** mode shows both reserves. BLUFOR issues an order to move into Gravia. OPFOR reinforces it. Both reach town after 30 occupied campaign seconds. These prototype markers expose both sides for testing. The command map and engagement system are later milestone items.

Each War Master reviews Gravia every 15 campaign seconds, after due movements arrive. Each starts with a dated briefing. A reserve in town updates its side's report from the local formation records. At the depot, a War Master retains its last report for 120 seconds. An outbound order costs 40 depot supply and requires at least 16 personnel and enough strength to match the reported opposition. A reserve in town withdraws if stock or strength falls below those thresholds. An idle reserve at the depot can initiate again when enough stock or personnel returns and its report is current. Travel takes 30 campaign seconds in this fixture.

Look for `[DCAC WM]` in the server RPT. Each order and change in hold rationale records the side, campaign second, report, personnel, stock before commitment, cost, reason and order ID. The dedicated regression changes stocks and personnel on independent campaign records to exercise withdrawal and counterattack for both sides. Combat resolution, automatic resupply and changes of town ownership are outside this prototype.

Select **Clock regression (one reserve)** under **Campaign command** to repeat the PR #8 player join/rejoin test. In that mode the red triangle moves from East depot to Gravia after 30 occupied seconds, and the server logs `redeploy_east` once. Both modes start fresh on mission load.

### Campaign state and clock

For the command prototype, choose **BLUFOR command prototype** under **Campaign command** on a dedicated server. From a BLUFOR slot, use **Claim BLUFOR command**, then **Order reserve to Gravia**. Open the standard map or use **Open command map**. The reserve's position, assignment, and the latest BLUFOR report on Gravia update automatically, including while the map is open. Nearby labels are drawn on separate rows. Use **Return command to AI** while the move is pending. The reserve should still arrive after the remaining campaign time. The prototype supports one commander and one reserve. Player orders use 30-second travel and the same assignment queue as the AI.

`DCAC_fnc_newAltisFront` creates a server-owned record with stable string IDs for the campaign, locations, formations and orders. Stocks belong to locations and reports belong to each side. A move has an absolute arrival time. Reissuing the same order ID with identical parameters is safe. A server tick drains due orders in arrival order, releases each formation and retains its completed order for inspection. While the mission is running, the clock samples occupancy once per mission second and credits intervals with human players at both ends.

The regression script runs against the same SQF functions as the bundled mission. From the repository root, run `sqfvm -a -v ".|/" --input-sqf tests/campaign.sqf` and look for `DCAC PASS: campaign state and clock`. In-engine acceptance also requires a FASTER session. Join, leave before the arrival, let the empty mission remain running for over 30 seconds, then rejoin. Verify the order finishes only after the remaining active time and a second joining player sees the same marker.

### Gravia engagement

Select **Gravia engagement** under **Campaign command** on Altis. Both reserves reach Gravia after 30 occupied campaign seconds. Join a BLUFOR slot and approach Gravia from the south. The armed test helicopter is marked near the staging area. A second player can fly it while the ground player stays with the patrol.

The server materializes the two detachments within 500 m of a ground player or 2 km of an airborne player. The engagement stays live while anyone remains within 750 m on the ground or 3.5 km in the air. After 90 occupied seconds outside both ranges, the server stores the survivors' positions, facing, and overall damage. Re-enter the area to see the same survivors. The last human disconnecting stores the snapshot immediately and freezes campaign time. The prototype stores this data for the current mission session.

For the player acceptance run, observe a casualty, leave both ranges until the RPT records retirement, and return to confirm the casualty stays gone. Then have the pilot turn away and come back while the ground player stays nearby. Check that the RPT retains the same live generation. Look for `[DCAC ENGAGEMENT]` for spawns, casualties and snapshot positions.

### Named campaign saves

On a dedicated server, set **Dedicated campaign save** to **Altis Alpha** or **Altis Bravo** in the mission parameters. Both use the same Altis mission with independent ownership, stock, orders, and campaign time. Select **Temporary (no save)** for a fresh prototype run.

Keep the same FASTER profile name, profile directory, campaign command mode, and slot to resume. The server creates an initial checkpoint, saves on the last player's departure, and checkpoints every 60 occupied campaign seconds when there is no live engagement. While an engagement is live, periodic saves wait until it can be stored safely. A save from an incompatible build or mode blocks startup and reports the reason under `[DCAC SAVE]` in the RPT. See [campaign storage and FASTER recovery](docs/campaign-storage.md).

### Dedicated smoke test on Windows

Use an existing Arma 3 dedicated-server installation. From the extracted smoke-test kit run:

```powershell
.\Run-DedicatedSmoke.ps1 -ServerExe 'D:\Arma3Server\arma3server_x64.exe'
```

Substitute the path to your server executable. The kit includes the campaign mod and a server-only test addon. From a source checkout, build with `hemtt build --no-bin` and run `tests\Run-DedicatedSmoke.ps1` with `-ModPath .hemttout\build`. The launcher uses a fresh temporary profile, local loopback and port 24820 (override with `-Port`). It stops its own process at completion and prints the RPT directory. The existing FASTER profile is separate.

Arma loads the normal Altis scenario. The test addon runs the regression cases against the engine-registered SQF functions on independent campaign records, then checks the live campaign after 35 seconds with no players. A passing RPT shows `[DCAC TEST] PASS`. A failed assertion, script error, early exit or timeout fails the launcher. Add `-GraviaEngagement` to start the engagement mission mode. The optional test addon drives synthetic observer positions around server-local units to verify persistence and air coverage. Use `-CampaignSlots` to restart one disposable profile through Alpha, Bravo, Alpha, and Bravo. Use `-RunRoot` to retain the isolated RPT under a directory you choose. Player-visible replication and pilot support still need human clients.
