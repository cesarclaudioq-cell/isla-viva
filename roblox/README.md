# ISLA VIVA — Roblox prototype source 0.6.0-dev

Independent Roblox/Luau project for **ISLA VIVA – El desafío de los millonarios**. This source is not yet a published experience or a tested place file.

## Implemented in this development branch

- Server-owned player survival state and periodic HUD synchronization.
- Basic expedition registration; Studio permits solo testing after the profile load completes, while published sessions require the configured minimum of 8 players and cap at 12.
- Procedural first-pass Jurassic island: terrain, river, bridge, temporal station, rival camp, ancient ruins, chest, water spring, extraction gate, vegetation and atmospheric lighting.
- Cross-device ProximityPrompt interactions for joining, collecting water, finding the key, opening the treasure chest and extracting the relic.
- Server-side inventory validation; the ancient key is consumed to open the chest and the relic must be carried to the extraction gate.
- Expedition objective text displayed in the HUD.
- Temporary alliances support invitations, accept/decline, expiry, leader handoff and disconnect cleanup.
- The mobile HUD includes create-alliance, invite-nearby, accept/decline invitation, break-alliance and touch controls to use water, rations, medkits and bandages.
- Invitations expire after 30 seconds and the server checks same-expedition membership, leadership, capacity and physical proximity.
- Expedition rounds track each participant's outcome and finish when all participants extract, are eliminated, disconnect or the 30-minute timer expires.
- Energy drains while moving and recovers while resting.
- The simulated day/night clock also updates Lighting smoothly. Jurassic temperature follows the same clock; high elevations can become cold, heat increases hydration/energy use, and the river/camp shelters reduce exposure. The HUD thermal index is 0–100, not Celsius.
- Server-side dinosaur AI supports patrol, target acquisition, pathfinding pursuit and cooldown-based non-graphic attacks for rigged NPC models tagged `IslaVivaDinosaur`.
- Dinosaur attacks and survival needs use the same authoritative player-health value.
- Downed players can be revived by another living participant in the same expedition using a hold-to-help ProximityPrompt; the rescue window is 45 seconds.
- If not revived, or if the match timer expires, a configured share of droppable expedition inventory appears as physical loot for eligible participants in that same round. Permanent entitlements are kept separately.
- A persistent profile service stores Petals, XP, permanent entitlements and last rewarded match with schema versioning, guarded session ownership, UpdateAsync retries, 60-second autosaves and BindToClose saving.
- A confirmed treasure extraction grants a fixed, non-random reward of 60 Petals and 40 XP; the same match cannot award it twice. The HUD displays the current Petals and XP.
- Remote expedition joining is checked against the actual console position; clients cannot mark prototype missions complete directly.
- Server-side actions also verify active expedition membership before allowing mission interactions or consumable use; dinosaur AI only targets living members of the active Jurassic match.
- Expedition inventory and temporary match state are deliberately excluded from persistent profile data.

## First vertical slice flow

1. Spawn at the **Temporal Station**.
2. Use the expedition console to enter the Jurassic round.
3. Explore the jungle and cross the river bridge.
4. Examine the ancient stele in the ruins to obtain the key.
5. Open the millionaire's chest and recover the relic.
6. Reach the extraction portal with the relic to finish the expedition.

A spring provides water during the journey. The camp, shelters, ruins and extraction gate are arranged as recognizable landmarks.

## Visual standard

The conceptual trailer remains the visual target. The current map is a **procedural blockout**, not the final cinematic art pass. It establishes scale, layout, atmosphere and gameplay landmarks. It still needs custom hero assets, detailed dinosaur models and animation, authored vegetation/rocks, sound, effects, polished architecture and real-device optimization. Do not present this blockout as the finished visual quality.

## Test plan

See [PLAN_DE_PRUEBAS_Y_CRITERIOS_DE_ACEPTACION.md](docs/PLAN_DE_PRUEBAS_Y_CRITERIOS_DE_ACEPTACION.md) for the step-by-step acceptance checks before publishing.

## Open in Roblox Studio

Roblox Studio runs on Windows and Mac, not Android: https://create.roblox.com/docs/studio/setup

The project uses Rojo and the `roblox/default.project.json` mapping. On Windows, the source should be synced into Studio with Rojo, then tested in a separate unpublished place. Follow the exact setup steps in the technical status document.

## Automated source validation

The branch now includes a GitHub Actions workflow that runs on branch updates and pull requests. It attempts to build the place with Rojo and compile every Luau source file with the official Luau compiler, then stores the generated place file as a short-lived CI artifact. This checks project mapping and syntax only; it does not simulate Roblox services, player behavior, DataStores or Roblox Studio rendering.

## Verification status

- Source version: **0.6.0-dev**, branch: `roblox-foundation-stabilization`.
- The source files have been saved and re-fetched from GitHub to verify that the branch contains them.
- It has **not** been run in Roblox Studio, tested with multiple clients, tested on Android, or published.
- Terrain generation, temperature zones, ProximityPrompt interaction, character teleporting, profile DataStore calls and all Lua runtime behavior still require Studio verification.
- When Studio DataStore access is disabled, the development code allows local play without saving. In a published server, a profile that cannot be loaded is blocked from starting an expedition to avoid playing with unverified permanent progress.
- The generated island does not yet contain a fully animated dinosaur AI or final imported art assets.

## Still required before public release

- Roblox Studio run and error-log review; test with 1 Studio client and then 2+ clients.
- Verify DataStore loading, session locking, autosave, leave-save and shutdown-save using a separate test experience. The current profile schema is version 1 and stores only Petals, XP and permanent entitlements.
- Add the actual reward/economy flows that grant Petals and XP; the stored fields are foundations, not a finished economy.
- Add cross-server matchmaking and session reservation; the current player list is server-local.
- Studio verification of revive timing, physical loot pickup, movement restoration and time-expiry outcomes.
- Balance temperature values and verify shelters, river cooling and heat penalties during a full match.
- Complete alliance invite/accept/leave/betrayal flow, secure player-to-player trading and persistent progression.
- Configure the maximum server player count in Roblox Studio/Creator Dashboard in line with the 12-player code limit.
- Import dinosaur models with rigs, tag them `IslaVivaDinosaur`, add animations/sounds and test navigation and behavior.
- Replace the procedural blockout with hero environment assets, scene polish, audio, VFX and mobile performance profiles.
- Integrate Marketplace receipt processing, permanent purchase restoration and policy review.
- Build spectator mode with free predictions only; no betting or paid chance-based rewards.

No paid random crates or betting. Permanent entitlements are separate from match-carried items and are never removed by elimination.
