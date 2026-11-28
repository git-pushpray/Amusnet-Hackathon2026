# Amusnet Hackathon 2026

A 2D choice-driven adventure about a crow chasing a walnut through a city (theme: Butterfly Effect). The design lives in [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md); read [AGENTS.md](AGENTS.md) before changing the game.

## Run it

Open `project.godot` in **Godot 4.7.2** and press **F5**. The main scene is `scenes/main.tscn`.

## Main menu

The game opens zoomed in on the crow on the tree. Click the outlined walnut or press **Enter** or **Space** to start. The outline disappears on Play, and the HUD and debug button appear after the camera zooms out.

## Play

The walnut bounces off the helmet of a delivery rider and lands on the bag. Steer the crow with **W A S D** and chase it. Fly down to land, use **A/D** to walk and **W** to take off. Near the delivery bag you can peck it or leave it; either way the rider later stops, looks around and rides on, and a cat strolls in a few seconds after the bag. At the intersection a low-flying crow can be hit by the bus, which restarts the run. Follow the walnut to the sewer grate and land on it. Once the light finds the walnut, a pigeon drops in, steals it and flies it up over the rooftops; chase it from the lamp to the roofs. On the last roof it drops the walnut, the crow takes it, and the end credits roll.

## Test controls (debug panel, top right)

- **D button** or **F1** toggles the panel. **T** works while the panel is open.
- **T** or **Start decision**: slows time, starts the 8 s clock and shows two test choices.
- In the choice ring: **Left/Right** + **Enter**/**Space**, **1–2**, or the **mouse**. Doing nothing for 8 s counts as "do nothing" and pushes Ordinary one step.
- **+10%** buttons push each ending (Apocalypse, Ordinary, Miracle); **Reset** clears them.

The debug panel is for testing only; remove `DebugPanel` from the main scene before shipping.

## Layout

```
scenes/main.tscn          Main scene. The map sits under the World node.
scenes/map/               Street and park maps, walnut story, crow controls
scenes/ui/                Character frame + decision clock, choice ring, debug panel
scenes/ui/shaders/        Destiny colouring, time-stop grey, pixel scaling
assets/                   City, crow and walnut sprites; assets/audio/ holds music and sound effects (docs/AUDIO_PLAN.md)
scenes/audio/audio.gd     `Audio` autoload: music crossfades and sound effects
art/ui/                   Frame, clock and choice ring sprites
art/fonts/                VT323 (OFL licence included)
docs/                     Game design document
```

## Using the UI from gameplay code

```gdscript
$ChoiceRing.ask(["Leave", "Peck"], 0)                             # 1-2 choices, starts the clock; 2nd arg = "leave" choice, pushes Ordinary
$ChoiceRing.chosen.connect(func(index): ...)                       # 0 left, 1 right
$CharacterFrameHUD.decision_ended.connect(func(timed_out): ...)   # timed_out = player did nothing
$CharacterFrameHUD.push_destiny(&"miracle")                       # one step toward an ending: apocalypse, ordinary, miracle
```
