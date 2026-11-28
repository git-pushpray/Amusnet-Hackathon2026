# Amusnet Hackathon 2026

A 2D choice-driven adventure about a crow chasing a walnut through a city (theme: Butterfly Effect). The design lives in [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md); read [AGENTS.md](AGENTS.md) before changing the game.

## Run it

Open `project.godot` in **Godot 4.7.2** and press **F5**. The main scene is `scenes/main.tscn`.

## Test controls (debug panel, top right)

- **T** or **Start decision**: slows time, starts the 8 s clock and shows three test choices.
- In the choice ring: **arrow keys** + **Enter**/**Space**, **1–3**, or the **mouse**. Doing nothing for 8 s counts as "do nothing".
- **+10%** buttons push each ending (Apocalypse, Ordinary, Miracle); **Reset** clears them.

The debug panel is for testing only; remove `DebugPanel` from the main scene before shipping.

## Layout

```
scenes/main.tscn          Main scene. Put the map under the World node.
scenes/ui/                Character frame + decision clock, choice ring, debug panel
scenes/ui/shaders/        Destiny colouring, time-stop grey, pixel scaling
art/ui/                   Frame, clock and choice ring sprites
art/fonts/                VT323 (OFL licence included)
docs/                     Game design document
```

## Using the UI from gameplay code

```gdscript
$ChoiceRing.ask(["Peck the bag", "Ignore it", "Follow the bike"])  # 1-3 choices, starts the clock
$ChoiceRing.chosen.connect(func(index): ...)                       # 0 top, 1 right, 2 left
$CharacterFrameHUD.decision_ended.connect(func(timed_out): ...)   # timed_out = player did nothing
$CharacterFrameHUD.push_destiny(&"miracle")                       # one step toward an ending: apocalypse, ordinary, miracle
```
