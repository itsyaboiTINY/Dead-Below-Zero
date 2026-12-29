# Dead Below Zero | Milestone 4

## Play

Open DeadBelowZero.exe in DeadBelowZero-M4-Windows. Keep DeadBelowZero.pck beside it. The local Godot 4.4.1 editor-capable executable runs the packed game without an installation. Its size is larger than a stripped release export. The launch defaults to the original windowed viewport. To reproduce the 1080p view, start the executable with --borderless --resolution 1920x1080.

Press Esc to pause and open settings. Select Low, Medium or High, then adjust Master, Music, Effects and Ambience. Resume or press Esc to save in user://presentation.cfg. Medium is the default. Existing controls, weapon stats, prices, routes, progression and the four-perk limit remain in place.

## Preservation

Before edits, all 71 project files and five Windows build files were copied to DeadBelowZero-M3-Backup-20261217-215254. Their counts and individual SHA-256 hashes matched. Baseline benchmarking used a separate working copy. The Milestone 3 build and both older milestone backups remain separate.

## Presentation

- One continuous 32 by 18 quay retains the original movement bounds, rectangular obstacles, spawn points, station locations, damage logic and navigation. Visual mesh instances carry no gameplay colliders.
- Original industrial dock assemblies include snowy concrete, tracks, cracked surfaces, worn metal, pipes, machinery, freight, warning markings, fencing, a wreck and a beacon. Repeated fixtures share imported meshes.
- Ten character models use a common six-part rigid rig. The survivor carries the equipped weapon. Local procedural motion covers breathing, gait, sprint, aim, recoil, magazine handling, switching, hit reactions and collapse. Enemy animations follow existing attack states. Extra charge chevrons and an expanding howl ring reinforce boss cues.
- Five weapons have independent magazine, action and illuminated core pieces. Tier color also appears in muzzle flashes and tracers. Steam, snowfall, fog, flickering amber fixtures, contact shadows and cold directional lighting separate combatants from the dock.
- The industrial HUD shows health, weapon slots, reload bars, perk symbols, round, hostiles, points, boss state, hit direction, contextual prompts and restart controls.
- The sound library includes five weapon reports, reload and switching, dry fire, footsteps, hit effects, zombie voices, three boss calls, purchases, power, rounds, revival, death and three looping beds. A pool of 20 effect voices limits concurrent playback.
- Low reduces snowfall, disables fog, steam, corner lights and directional shadows, and reduces ordinary enemy pose updates. Medium uses a 1024 shadow atlas, 370 flakes and roughly 30 Hz ordinary enemy posing. High uses 2048, 650 flakes and full-rate posing. Player, boss and simulation updates remain independent of these animation limits. The project uses shared meshes, vertex colors, procedural materials, shared projectile pooling and a single shadow-casting directional light.

## Editable assets

The source directory contains cast.blend, arms.blend, dock.blend and fixtures.blend, plus their matching Python generators. Blender MCP was unavailable. Local Blender 5.3 generated the assets. The GLBs in maps are exported with library origins aligned for runtime instancing. Preserve child names and pivots when editing. The generators overwrite their associated Blender and GLB files. Runtime animations live in actors/visual.gd. source/soundtrack.py generates the WAV library with Blender's bundled Python and NumPy.

## Performance verification

Hardware used was an AMD Ryzen 5 3600 and NVIDIA GeForce GTX 1080 Ti with the Godot 4.4.1 OpenGL compatibility renderer. The framebuffer was read back as 1920 x 1080. Installed RAM capacity was not independently confirmed.

| Build | Median frame | 95th percentile | Last sampled draw count |
| --- | ---: | ---: | ---: |
| Milestone 3 | 10.27 ms | 14.34 ms | 1,658 |
| Milestone 4 Low | 6.22 ms | 8.80 ms | 624 |
| Milestone 4 Medium | 7.17 ms | 10.63 ms | 836 |
| Milestone 4 High | 7.08 ms | 10.34 ms | 809 |

Each build ran the same scripted movement, aiming, firing, enemy replenishment and boss workload with 36 enemies. tests/bench.gd discards 60 warm-up frames and measures 360 rendered frame intervals with VSync disabled. Each render advances simulation by a fixed 1/60 second. The small High versus Medium difference is within plausible run variation. These short runs met the 16.67 ms target at p95. They do not guarantee a locked 60 FPS during every late-round encounter.

## Automated results

| Suite | Result |
| --- | --- |
| presentation | Passed all rigs, gait, damage, death, gun changes, reload poses, tier accents, 23 audio resources, bus mute controls, settings and presets |
| loop | Passed movement, aim, hitscan, cooldowns, reload, pursuit, damage, scoring, death and restart |
| progression | Passed weapons, hit effects, sprint, entry points, doors, purchases, ammunition and mystery box. Updated the obsolete 4,000-byte placeholder check for the pooled sound library |
| run_round | Passed the opening round, paid gate, break and next round |
| milestone | Passed inventory, perks, upgrades, all enemy attacks, boss timing, rewards, navigation and power |
| routes | 240 seeded paths passed |
| stress | Passed 240 simulation steps at each population. Median and p95 were 1.44 and 3.34 ms at 55 enemies, 3.84 and 5.90 ms at 120. Simulation only |
| soak | Passed 15 assisted rounds, all nine enemy types, boss rotation, death and full reset. Used scripted aim, immunity, extra funds and refills |

The separate packaged build loaded the main scene, rendered 240 frames and initialized stereo WASAPI at 48 kHz. Screenshots show staged gameplay using the actual game renderer and existing mechanics. The High preset was used for the scene captures.

## Reproduction

From the source folder, import in Godot 4.4.1 before running the scripts. Use the engine executable in place of godot if it is not on PATH.

    godot --headless --import
    godot --headless --script tests/presentation.gd --quit-after 1800
    godot --borderless --resolution 1920x1080 --disable-vsync --script tests/bench.gd -- 1
    godot --borderless --resolution 1920x1080 --script tests/render.gd

Substitute each suite name for presentation. Use 0, 1 or 2 for Low, Medium or High. source/package.gd writes the M4 PCK and license notices into the sibling Windows build directory.

## Limitations and manual checks

- Review audio loudness, looping, timing, close-range visual readability and comfort with physical controls during a sustained live run. Audio data, bus behavior and the output device were verified programmatically. The mix has not been evaluated by ear.
- Animation uses rigid articulated parts. Reload motions are stylized. Visual poses do not move damage volumes.
- The older Windows certificate-store startup error persists during offline runs. Headless importing also logged dummy-renderer texture readback messages. GPU captures and runtime loading succeeded. A verbose shutdown log noted one unclaimed Ambience string name.
- No additional maps, mechanics or post-Milestone 4 development are included.
