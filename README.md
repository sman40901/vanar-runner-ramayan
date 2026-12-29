# Vanara Army

A Ramayana crowd runner made with Godot 4.8. Lead one commander, grow an army of vanaras, build the Ram Setu and fight through the war of Lanka. Twenty levels, with Ravan as the last. When a great enemy is beaten, Ram, Lakshman or Hanuman appears and strikes the final blow.

## Open it

1. Install Godot 4.8 (standard version) from https://godotengine.org/download.
2. In the Godot start window choose **Import** and pick `project.godot` in this folder.
3. The first opening takes a little longer, because Godot prepares the models and textures.
4. Press **F5** to play. Drag with the mouse, or use the arrow keys or A and D.

Ready-made test builds are in `builds/`: a Windows program and an Android `.apk`.

## Where things are

| Folder | What it holds |
| --- | --- |
| `data/` | Levels, places, enemies and bosses. Change the game here, without code. |
| `src/simulation/` | The rules of a run. No pictures, no sound. |
| `src/presentation/` | Shows a run: characters, traps, camera, effects. |
| `src/world/` | Builds land, sea, sky and scenery for each place. |
| `src/ui/` | Menu, in-game display and result panel. |
| `src/autoload/` | Saving, settings and sound, available everywhere. |
| `src/data/` | Describes what a level, enemy or place file may contain. |
| `scenes/` | Godot scenes that put the scripts together. |
| `shaders/`, `materials/` | How fur, gold, stone, water, fire and sky look. |
| `assets/` | Models, textures, sounds, fonts and icons. |
| `tools/` | Scripts that make the models, textures and sounds. |
| `tests/` | Automatic checks and screenshots. |
| `docs/ARCHITECTURE.md` | How the parts work together, and how to extend them. |

## Common changes

- **Change a level:** open a file in `data/levels/` and edit its items in the Inspector.
- **Add a level:** duplicate a level file, edit it, then add it to `data/level_catalog.tres`.
- **Make an enemy stronger:** open it in `data/enemies/` and change `strength`.
- **Change colours, light or fog of a place:** open it in `data/themes/`.
- **Change what a moment sounds and feels like:** see the table at the top of `src/presentation/effects/run_feedback.gd`.

## Checks

```
godot --headless --path . -s tests/rules_test.gd
godot --headless --path . -s tests/balance_report.gd -- beginner 30
godot --headless --path . tests/frame_cost.tscn
godot --path . tests/ui_check.tscn
godot --path . tests/screenshots.tscn -- <folder> 5:205 9:300
```

If you changed a script in `src/data/`, delete the folder `.godot/exported` before you export. Godot keeps old converted level files there and would reuse them.

After every export, also check the finished build itself, from a folder outside the project. It compares all saved values with the project and plays the twenty levels:

```
godot --headless --main-pack <path to VanaraArmy.exe> -s <path to this project>/tests/build_check.gd
```

## Before publishing

- Choose your own package name in **Project > Export > Android** (now `com.example.vanaraarmy`). It can't be changed after the first release.
- The `.apk` in `builds/` is signed with a test key. Google Play needs your own release key and an `.aab` file.

## Credits

Models, textures and sounds are made by the scripts in `tools/`. Fonts: Baloo 2 and Yatra One, SIL Open Font License (see `assets/fonts/`).
