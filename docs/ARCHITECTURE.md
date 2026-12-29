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

`CrowdRenderer` draws a whole crowd in one call. Each vanara carries four numbers: running phase, effort, cheer and fur tint. `shaders/include/character_pose.gdshaderinc` moves legs, arms and tail from those numbers on the graphics chip. The commander and Hanuman are single `Figure`s with real fur: the same surface drawn several times, each layer a little higher.

Scenery is placed by `Scatter` in blocks of 36 metres. Blocks behind the camera or lost in the haze are not drawn.

## Adding things

**A new trap**
1. Add its name to `TrapItem.Kind`.
2. Write its rule in `src/simulation/elements/`, extending `TrapElement`, and create it in `ElementFactory`.
3. Write its picture in `src/presentation/elements/`, extending `ElementView`, and create it in `ElementViews`.

**A new enemy** needs no code: add an `EnemyData` file with a model, strength, size and speed.

**A new great enemy**
1. Sculpt it in `tools/asset_sculptor/champions.js`, as a body and an arm.
2. Add a `BossData` file in `data/bosses/`: its strength, how it attacks, what it shouts and which `hero` ends the fight. `FinaleView` then shows that hero in front of the army, and the arrow or leap that ends the fight.

**A new level:** add a `LevelData` file in `data/levels/` and put it in `data/level_catalog.tres`. The order in the catalog is the order in the menu. `SaveGame` remembers results by the name of the level, so levels can be moved without losing them.

**A new place**
1. Add it to `ThemeData.Place` and give it a profile in `TerrainField`, ridges in `Horizon` and a cover in `GroundBuilder`.
2. Write its scenery in `src/world/places/` and create it in `LevelWorld`.
3. Add a theme file in `data/themes/`.

## Models, textures and sounds

- `tools/asset_sculptor`: sculpts every model. `npm install`, then `node build.js` or `node build.js captain temple`.
- `tools/texture_painter/make_textures.py`: paints the textures (needs numpy and Pillow).
- `tools/audio_synth/make_audio.py`: makes the sounds (needs numpy). The music is then turned into `.ogg`.

To use a model from an artist instead, replace the `.glb` file of the same name. Characters stand 2 units high, face -Z, and carry limb data in their texture coordinates; `sculpt.js` describes it.

## Graphics quality

`Settings` holds three levels. Low turns off real shadows, fur layers and glow, draws at 70 % size and thins out plants. Phones start on Balanced.
