# The Walnut Effect

A 2D choice-driven adventure about a crow chasing a walnut through a snowy city (Amusnet Hackathon 2026, theme: Butterfly Effect). Small optional choices along the way chain into one of three city destinies: Apocalypse, Ordinary or Miracle. The story is told without dialogue, through animation, sound and music.

The design lives in [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md); read [AGENTS.md](AGENTS.md) before changing the game. What is built so far is tracked in [docs/PROGRESS.md](docs/PROGRESS.md) and [docs/ROADMAP.md](docs/ROADMAP.md).

## Run it

Open `project.godot` in **Godot 4.7.2** and press **F5**. The main scene is `scenes/main.tscn`. The game starts fullscreen; its 480×270 world is scaled up with sharp pixels.

## Controls

| Key | Action |
| --- | --- |
| **W A S D** | Fly. Fly down to land; on the ground **A/D** walk and **W** takes off |
| **E** | Interact with an outlined target (opens a choice), pick up an item |
| **Q** | Drop the item the crow is carrying |
| **Left/Right** + **Enter/Space**, **1–2**, mouse | Pick an option in the choice ring |
| **Esc** | Pause menu |

On the main menu, click the outlined walnut or press **Enter** or **Space** to play; press **S** or click the settings carving for music and sound volume.

## Play

The game opens close on the crow in the walnut tree and zooms out when you press Play. The crow pecks the walnut loose; it bounces off a delivery rider's helmet onto his bag, and the chase starts.

- Outlined people, animals and props along the street offer a timed choice (8 s, time slows). Doing nothing counts as leaving it. Choices include pecking the rider's bag, waking the sleeping cat and pulling a balloon from the cart, plus optional ones such as returning a girl's mitten or stealing the hydrant's valve wheel.
- Each choice sets off a domino chain of consequences across the town. The HUD ring shows destiny progress.
- **Apocalypse:** the woken cat starts the fire chain: a live garland cable drops on the corner house and, if the hydrant's water is stopped, the fire spreads and people flee.
- **Miracle:** a chain of favours (shirt back to grandma, mitten back to the girl, three light strings hung, the star on the town fir) dresses the street for Christmas and ends in fireworks.
- **Ordinary:** anything short of a finished chain leaves the town as it was.
- At the crossroad the bus comes over the rise straight at the camera; a low-flying crow in its path is hit. Other hazards (posts, a live wire, a tangled string, a snowball) end the run too. Each premature ending breaks the screen like glass and restarts the run.
- The walnut drops through a sewer grate; a pigeon steals it and flies it over the rooftops. Chase it to the last roof, where the crow takes the walnut, looks out over the city of its destiny, and the end credits roll.

The mouse sewer sequence is scaffolded in `scenes/map/mouse_sequence.gd` but switched off (`MOUSE` in `scenes/map/roadmap.gd`) until its art exists. Feature switches for hazards, the lost-walnut tracker, vignettes and escalation live in the same file.

## Test controls (debug panel)

- **F1** toggles the panel. **T** works while the panel is open.
- **T** or **Start decision**: slows time, starts the 8 s clock and shows two test choices.
- **+10%** buttons push each ending (Apocalypse, Ordinary, Miracle); **Reset** clears them.

The debug panel is for testing only; remove `DebugPanel` from the main scene before shipping.

## Layout

```
scenes/main.tscn            Main scene. The map sits under the World node.
scenes/map/street.gd        Crow controls, the walnut story, hazards and the rooftop ending
scenes/map/dominoes.gd      Choice labels and every consequence chain
scenes/map/reckoning.gd     Decides the destiny from the choices made
scenes/map/interactions.gd  Optional interactions (roadmap section 2)
scenes/map/errands.gd       The Miracle chain: carrying items back to their owners
scenes/map/fire_chain.gd    The Apocalypse fire chain
scenes/map/roadmap.gd       Feature switches
scenes/ui/                  Main menu, settings, pause menu, HUD and decision clock, choice ring, end credits, debug panel
scenes/ui/shaders/          Destiny colouring, time-stop grey, screen shatter, pixel scaling
scenes/audio/audio.gd       `Audio` autoload: music crossfades and sound effects
scenes/fx/                  Choice ripple effect
assets/                     City, characters, consequences and audio (see docs/AUDIO_PLAN.md, AUDIO_INVENTORY.md)
art/ui/, art/fonts/         UI sprites; VT323 font (OFL licence included)
tools/                      Asset generators, street builder, test drivers
docs/                       Design, progress, roadmap and audio docs
```

## Tools

- `tools/build_winter_street.py` rebuilds the street's `wc_*` nodes from the winter city `level_layout.json`.
- `tools/reckon_check.gd` self-checks the destiny rules: `Godot --headless --path . -s res://tools/reckon_check.gd`
- `tools/autopilot.gd` plays real runs and logs each run's choices and ending; `tools/capture.gd` saves screenshots during play. Both must be added as autoloads while testing; see the header of each file.

## Using the UI from gameplay code

```gdscript
$ChoiceRing.ask(["Leave", "Peck"], 0)                             # 1-2 choices, starts the clock; 2nd arg = "leave" choice, pushes Ordinary
$ChoiceRing.chosen.connect(func(index): ...)                       # 0 left, 1 right
$CharacterFrameHUD.decision_ended.connect(func(timed_out): ...)   # timed_out = player did nothing
$CharacterFrameHUD.push_destiny(&"miracle")                       # one step toward an ending: apocalypse, ordinary, miracle
```
