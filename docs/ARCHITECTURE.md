# How Vanara Army is built

## The main idea

The rules and the pictures are kept apart. The simulation can play a whole level without a window, and the views only show what the simulation says. That is why levels can be tested in seconds, and why a new look can't break the rules.

```
data/*.tres ──► RunSimulation ──(state, signals)──► views, camera, sound, HUD
                     ▲
              SteeringInput
```

| Layer | May use | Must not use |
| --- | --- | --- |
| `src/data` | nothing | anything else |
| `src/simulation` | data | nodes, sound, pictures, settings |
| `src/world` | data, rendering helpers | the simulation |
| `src/presentation` | simulation (reading only), world | the interface |
| `src/ui` | simulation (reading only), settings | the world |
| `src/main.gd` | everything | |

## One frame

1. `SteeringInput` turns touch, mouse, keys or gamepad into a position on the road.
2. `RunScene.advance()` calls `RunSimulation.step()`.
3. Each `LevelElement` near the army applies its own rule.
4. Events such as `RunEvent.GATE_GOOD` are sent out. `RunFeedback` answers with sound, dust and shake.
5. Every `RunView` reads the new state and draws it. The camera and HUD follow.

## Drawing hundreds of vanaras

`CrowdRenderer` draws a whole crowd in one call. A phone can't move hundreds of skeletons, so `tools/cast_baker` turns each rigged character into a light model with a motion texture: one column for each vertex, one row for each frame of two movements. `shaders/crowd_figure.gdshader` reads the right row. Each figure carries its phase, whether it moves or rests, and its brightness.

Characters who stand alone (the commander, Hanuman, Ram, Lakshman and the great enemies) are `Actor`s: the original rigged models from `assets/models/cast/`. The view that owns an actor chooses the moment of the movement, so a boss's blow lands exactly when the red area does.

Scenery is placed by `Scatter` in blocks of 36 metres. Blocks behind the camera or lost in the haze are not drawn.

## Adding things

**A new trap**
1. Add its name to `TrapItem.Kind`.
2. Write its rule in `src/simulation/elements/`, extending `TrapElement`, and create it in `ElementFactory`.
3. Write its picture in `src/presentation/elements/`, extending `ElementView`, and create it in `ElementViews`.

**A new enemy** needs no code: add the character to the list in `tools/cast_baker/bake_crowds.gd`, bake it, and add an `EnemyData` file with that model, strength, size and speed.

**A new great enemy**
1. Put its rigged `.glb` in `assets/models/cast/`. It needs the movements `idle`, `dead` and an attack.
2. Add a `BossData` file in `data/bosses/`: its model, height and strength, how it attacks and at which part of the movement the blow lands, what it shouts and which `hero` ends the fight. `FinaleView` then shows that hero in front of the army, and the arrow or leap that ends the fight.

**A new level:** add a `LevelData` file in `data/levels/` and put it in `data/level_catalog.tres`. The order in the catalog is the order in the menu. `SaveGame` remembers results by the name of the level, so levels can be moved without losing them.

**A new place**
1. Add it to `ThemeData.Place` and give it a profile in `TerrainField`, ridges in `Horizon` and a cover in `GroundBuilder`.
2. Write its scenery in `src/world/places/` and create it in `LevelWorld`.
3. Add a theme file in `data/themes/`.

## Models, textures and sounds

- The characters come from the ramayan-goldenaxe project (`assets/models/*.glb` there). Single characters are copied to `assets/models/cast/`; crowds are made with `godot --headless --path . -s tools/cast_baker/bake_crowds.gd -- <that folder>`.
- `tools/asset_sculptor`: sculpts the scenery and props. `npm install`, then `node build.js` or `node build.js palm temple`.
- `tools/texture_painter/make_textures.py`: paints the textures (needs numpy and Pillow).
- `tools/audio_synth/make_audio.py`: makes the sounds (needs numpy). The music is then turned into `.ogg`.

## Graphics quality

`Settings` holds three levels. Low turns off real shadows and glow, draws at 70 % size and thins out plants. Phones start on Balanced, where crowds have soft round shadows instead of real ones.
