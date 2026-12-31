# Changelog

## v0.2 - Public alpha

- Added Cold Start, a 96-second instrumental nu metal loop for runs. It uses the Music slider and stops on death. The menu keeps its original music.

- Added a free health pack just right of the south pistol rack. Walk over the green cross to restore up to 35 HP. It stays available at full health and restocks each round without stacking.

- The fifth kill drops a Minigun. Run over the gold marker within 10 seconds for 12 seconds of unlimited fire. Drops alternate with Insta-Kill. After the pickup or effect expires, earn 10 kills for Insta-Kill or 15–25 for the next Minigun.
- Pink Insta-Kill pickups last 10 seconds on the ground. Collect one for 15 seconds of lethal hits against regular enemies. Bosses take normal damage.
- Board the free cargo loader between the north weapon racks from round two with E or controller A. It returns three rounds after boarding. Keep firing your weapons while the loader absorbs half of incoming damage, rounded down, up to 60 points. It shuts down when depleted or after 20 seconds.
- The loader moves 15% slower and replaces sprint with a hydraulic slam. Hold Shift or left stick click to deal 120 damage within 3.25 units every three seconds. Cover blocks the slam. The HUD tracks battery, armor and cooldown.
- Added rotating barrels, a pickup countdown and a HUD timer. The Minigun uses neither weapon slot and leaves regular ammo intact. Pausing freezes both timers.

- Added the Harpoon rifle to the northwest rack in Maintenance Bay for 1,250 points and to the Mystery cache. It uses the existing rifle model and supports all three Overclocker tiers.
- Each shot deals 160 base damage to each of the first two enemies in line. Cover blocks penetration. The rifle holds five rounds with 40 in reserve and takes two seconds to reload.
- Added regression checks for single-target pistol shots, piercing target order, kill rewards and cover. Existing weapon tests now include the Harpoon rifle.
- Kept v0.1 records and settings formats, the active enemy cap and the audio pool unchanged.

## v0.1 — Initial public alpha

The previous internal build identifier was `0.142069`. This entry describes the first public feature set.

| Area | Included in v0.1 |
| --- | --- |
| Gameplay | Survive escalating waves on Casual, Normal or Hardcore. Sprint between purchases during five-second breaks. |
| Weapons and combat | Carry two weapons. Choose from a pistol, SMG, pump shotgun, assault rifle and LMG. Manage magazines and reserve ammunition. |
| Enemies and bosses | Walkers, Runners, Armored enemies, Exploders, Spitters and Lurkers. The Captain, The Behemoth and The Howler appear on rounds 5, 10 and 15. |
| Progression and perks | Earn points, restore power and buy up to four of eight perks. The Overclocker offers three upgrades per weapon. |
| Environments | Open gates from the frozen starting yard to reach equipment on both sides of the dock. |
| Graphics and audio | Snow, animated weapons, boss attack cues, original music and sound effects, graphics presets and separate volume controls. |
| User interface | Difficulty selection, combat HUD, pause and restart, credits and local top-ten scores. |
| Controller support | Twin-stick movement and aim, trigger fire, D-pad navigation and adjustable stick dead zones. |

### Known issues

The unsigned executable may trigger a Windows warning. Godot can log a certificate-store error at startup on restricted systems. Physical controller reconnection and clean-PC compatibility need further testing.
