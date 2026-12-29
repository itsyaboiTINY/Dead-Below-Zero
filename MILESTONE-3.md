# Milestone 3 implementation and verification

The full Milestone 2 folder was copied to DeadBelowZero-M2-20261217-213948 before editing. All 47 files matched SHA-256 hashes. The current project and portable build are separate from this checkpoint.

## Implementation

One main scene retains the original quay, weather, controls, shops and shooting. The yards have two new obstacles each. Shared reverse grid routing handles obstructed approaches, local spatial buckets narrow crowd separation checks, and hostile projectiles return to a reusable pool. Ordinary encounters cap active enemies at 55. A separate stress test deliberately exceeds the cap.

- perks/catalog.gd holds all eight prices, effects, icons, colors and the four-slot limit.
- weapons/arsenal.gd holds weapon profiles, tier costs and multipliers. actors/player.gd owns inventory, perks and revival.
- actors/roster.gd holds weighted spawn entries, enemy statistics, boss order and scaling. actors/zombie.gd handles attacks and telegraphs. encounter.gd coordinates projectiles, movement and rewards.
- maps/quay.gd places machines, obstacles, gates and entry points. shop.gd handles contextual prompts and transactions. waves.gd controls pacing.
- source/machine.blend and source/quay.blend are editable. Local Blender scripting generated the original cabinet because Blender MCP was unavailable. Re-export GLBs to maps. Running the Python generators overwrites the corresponding assets.
- The Windows build pairs a copy of the local Godot 4.4.1 executable with a runtime PCK and engine license notices. This uses the editor-capable binary, so it is larger than a stripped release. The packaging script is source/package.gd.

## Tests

After importing with Godot 4.4.1, run each headless suite from the project root with the following command, substituting the script name. Check for the final PASS or zero failures and review any script errors.

    godot --headless --script tests/milestone.gd --quit-after 1800

| Suite | Result |
| --- | --- |
| loop.gd | Passed movement, aim, nearest hit, reload, cooldown, kill points, pursuit, death and restart |
| progression.gd | Passed sprint, entries, shot effects, audio creation, recoil, damage toggle, death animation, purchases, mystery rolls and all five weapons |
| run_round.gd | Passed continuous opening round, gate payment, timed break and next wave |
| milestone.gd | Passed perk gating, all effects, limits, inventory switching, replacement, upgrades, enemy actions, boss timing, rewards and four obstacle approaches |
| routes.gd | 240 seeded route pairs, no failures |
| soak.gd | Passed 15 assisted rounds and reset. All nine types appeared. The test used scripted aiming, extra points, damage immunity and ammo refills to check progression |
| stress.gd | Passed 240 simulation steps per population. At 55 enemies median 1.39 ms and p95 2.89 ms. At 120 median 3.55 ms and p95 5.12 ms. These exclude rendering |

Run godot --script tests/render.gd to stage the combat preview and GPU crowd test. The GTX 1080 Ti rendered the OpenGL compatibility build at 1280 by 720. Two short 120-frame samples with 54 enemies after one self-detonation measured median 16.65 ms and p95 between 18.50 and 31.82 ms. The script advances a fixed simulation step per rendered frame. The packaged executable also loaded main.tscn and both models in a separate 160-frame GPU launch.

## Fixes and limitations

The first GPU preview revealed a boss bar overlapping the shop labels. The bar was moved above the play area and the new capture verified. A restart assertion used exact floating-point equality and was corrected to tolerate rounding. All suites then passed. Godot reports a Windows root certificate store error at startup. It did not block offline runs.

Manual playtesting remains for late-round balance without test assists, perk and point economy, sound mix, warning readability during swarms, prolonged performance and physical mouse-wheel feel. Crowd frame times varied between runs. The game uses simplified geometric collisions and original placeholder models and audio. The Captain is scheduled and persists within the encounter. No cross-round roaming, additional maps or roadmap expansions were added.
