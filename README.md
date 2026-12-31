# Dead Below Zero

![Version](https://img.shields.io/badge/version-0.2-157a92) ![Status](https://img.shields.io/badge/status-public%20alpha-orange) ![Engine](https://img.shields.io/badge/Godot-4.4.1-478cbf) [![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

Dead Below Zero is a single-player, top-down survival shooter set on a frozen industrial dock. Fight through waves of zombies and decide how much of each round’s earnings to spend on firepower, perks or access to new areas. Purchases leave your high score intact.

![An earlier gameplay capture showing the starting yard and weapon racks](source/yard-small.png)

## New in v0.2

Runs feature Cold Start, an original instrumental nu metal loop. Adjust its level in Settings with the Music slider.

Find the green cross just right of the free pistol rack on the south edge. Walk over it to recover up to 35 HP once per round.

Run over the gold Minigun marker within 10 seconds of your fifth kill. Hold fire for up to 12 seconds without using ammo. Your selected weapon returns automatically.

The next drop is pink. Collect Insta-Kill for 15 seconds of one-hit kills against regular enemies. Bosses still take normal damage.

From round two, board the cargo loader between the north weapon racks with E or controller A. Keep shooting and hold sprint to slam nearby enemies. The loader trades speed for protection and lasts up to 20 seconds. It returns three rounds after boarding.

The Harpoon rifle costs 1,250 points at the northwest rack in Maintenance Bay. Line up two enemies to hit both with one shot. It can also appear in the Mystery cache.

## Play the public v0.2 alpha

1. Open [GitHub Releases](https://github.com/itsyaboiTINY/Dead-Below-Zero/releases/tag/v0.2) and find the v0.2 pre-release. Choose **DeadBelowZero-v0.2-Windows-x64.zip** under Assets. The source archives require the editor.
2. Compare `Get-FileHash .\DeadBelowZero-v0.2-Windows-x64.zip -Algorithm SHA256` with the attached checksum. Extract all files to a writable folder.
3. Run **DeadBelowZero.exe**. Choose Casual, Normal or Hardcore and select Play. The game runs offline without Godot installed.

**System requirements** — 64-bit Windows, graphics drivers compatible with Godot’s OpenGL Compatibility renderer, and a keyboard and mouse or Xbox-compatible controller. Minimum CPU, RAM and GPU models have not been established.

## Survive the dock

- Pick up the free pistol on the south edge. Buy an SMG, shotgun, assault rifle or LMG and switch between two slots.
- Open the west gate to restore power. Visit The Overclocker in the east yard to upgrade a weapon. Choose up to four perks from eight options.
- Watch for six regular enemy types and three bosses. Use the five-second breaks to restock before the next wave.

## Controls

| Action | Keyboard and mouse | Xbox-compatible controller |
| --- | --- | --- |
| Move / sprint | WASD / hold Shift | Left stick / hold left stick click |
| Aim / fire | Mouse / left button | Right stick / right trigger |
| Reload | R | X |
| Interact or buy | E | A |
| Change weapons | 1, 2 or wheel | Y |
| Pause or resume | Esc | Start |
| Navigate / confirm / back | Arrows / Enter / Esc | D-pad / A / B |
| Toggle damage numbers | N | Keyboard only |

Open Settings to adjust graphics, four audio levels and both stick dead zones. Use Back to save. Pause to restart or return to the main menu.

Open the west gate to activate power. The east yard contains The Overclocker. The free pistol rack is on the south edge.

High Scores ranks the ten best local runs by points earned before purchases. Cleared rounds exclude the unfinished round. Runs are recorded after the first round starts, on death, restart, return to menu or normal window close. Paused time is excluded.

Windows saves are in %APPDATA%\Godot\app_userdata\Dead Below Zero. The game uses records.json, its recovery copy records.json.bak, and presentation.cfg. Credits and license notices are included alongside the game.

## Alpha limitations and roadmap

The Windows build is unsigned and may show a publisher warning. Scores are local. Physical controller reconnection and installation on a second computer remain unverified. See [test coverage](RELEASE-TESTS.md) and the [changelog](CHANGELOG.md).

Proposed priorities are clean Windows installation checks, physical gamepad testing and balance review using early player feedback. [Report bugs](https://github.com/itsyaboiTINY/Dead-Below-Zero/issues) with your version, hardware, difficulty, round and reproduction steps. See [contributing](CONTRIBUTING.md).

## Build from source

Import project.godot in Godot 4.4.1 stable and press F5. The project uses GDScript and the Compatibility renderer. Blender, Python and NumPy are only needed to regenerate artwork and sound. The optional Play.cmd assumes a sibling dbz-engine folder.

For a Windows x64 build, install matching 4.4.1 export templates and configure rcedit under Editor Settings → Export → Windows. From the project root in PowerShell, with the Godot console executable available as `godot`, run

```powershell
New-Item -ItemType Directory -Force ../Windows
godot --headless --import
godot --headless --export-release "Windows Desktop" ../Windows/DeadBelowZero.exe
```

The preset embeds the game data. Check for resource-editing warnings and follow [VERSIONING.md](VERSIONING.md) for packaging.

## Credits and license

Game by **itsyaboiTINY**. Original project code and assets are distributed under the [MIT license](LICENSE). Godot and its bundled components retain their own terms. See [asset origins](ASSET-LICENSES.md) and [engine notices](Godot-licenses.txt).
