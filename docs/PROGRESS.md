# Progress

What is in the game as of 2026-11-28 (after commit `7f139ec` on `main`, plus the rooftop ending), and what the design still asks for. The design itself is in [GAME_DESIGN.md](GAME_DESIGN.md).

## Commit history

| Commit | What it added |
| --- | --- |
| `ae853d1` | Game design document and agent guidance |
| `523ab4c` | Godot 4.7 project, character frame, decision clock, choice ring |
| `e6cd2f9` | Comments removed from scripts and shaders |
| `0d636d7` | Choice ring with whole left and right halves; the butterfly takes the crow's colour |
| `c23c4d0` | Street map with the walnut and crow story |
| `cad8d2e` | Park, sleeping cat choice, fullscreen, F1 debug toggle |
| `f55b7ea` | Delivery rider, bag choice, intersection bus crash, cat arrival |

## What plays now

1. The crow sits on the walnut tree in the snowy park, looks down and pecks the walnut loose.
2. A delivery rider cycles in on the pavement. The walnut hits his helmet, spins in an arc onto his delivery bag and rides along. He then cycles slowly (30 px/s against the crow's 90) so the crow can catch him. The player gets control of the crow.
3. While the rider is before x 740, pressing **E** near the outlined bag opens the **Peck / Leave** choice.
   - **Peck:** each peck (the first through the choice, then E again) makes him lurch forward, the walnut hopping on the bag. On the third peck, or when he reaches x 720 after any peck, he brakes and the walnut drops in the gutter, always before the cat. He gets off, looks around confused twice, gets back on and rides away. Steps 5 to 8 follow.
   - **Leave**, timeout, or never going near the bag: he speeds up and carries the walnut to the crossroad, passing the balloon cart (pressing **E** near it opens the **Leave / Tug** choice). He waits at x 1700 until the crow is within 160 px, the corner light turns amber, he hurries, it turns red and he stops so hard the back wheel lifts (a stoppie). The walnut flies off the bag into the bus lane and the bus sequence (step 8) plays. When the light is green again he gets off, looks around and rides away.
4. Every route was checked by an automated driver flying the crow at player speed (`never`, `leave`, `timeout`, `peck3`, `peck1`, Leave with tug and cat, Peck with tug and cat, crash at the light); all reach the sewer, and the crash resets.
5. About 3 s after the bag choice (or after the bag stretch ends), a cat walks in along the gutter. On the peck path it nudges the resting walnut on. It hops onto the curb and falls asleep.
6. Near the sleeping cat the **Leave / Disturb** choice opens. Disturb makes the cat knock over the glowing paint and pushes destiny one step toward Apocalypse.
7. (Peck path) The walnut rolls on down the street and stops against a balloon cart's wheel. When the crow comes down to it the **Leave / Tug** choice opens. Tug pulls one balloon free; it drifts back up the street, a dog trots after it, and destiny moves one step toward Miracle. Either way the crow then pecks the walnut on to the end of the pavement.
8. **The crossroad** at the end of the street: a cross road runs between the buildings and drops away over a rise, with a zebra crossing and traffic lights. When the crow comes near, the walnut rolls into the bus lane and waits there, flashing. The corner light turns amber, then red, and a bus comes over the rise roof first, then straight at the camera, growing, with its headlights on and the screen shaking.
   - A crow in the bus's path when it reaches the crow's line (on or low over the walnut) is knocked toward the camera, the screen shatters and the run restarts (premature ending).
   - A crow that waits, or flies above or beside the bus, is safe. The bus's draught flicks the walnut to the far curb, where it drops through a sewer grate.
   - If the cat knocked over the paint, glowing footprints cross the zebra.
9. The grate flashes. The crow lands on it and peers in; the camera sinks into the dark sewer, then a beam from the grate lights the walnut on a ledge. The mouse section will start here once it is built; for now the street fades out after 2 s (**Enter** restarts during that pause).
10. **Rooftop ending** (`scenes/map/rooftop.tscn`): the same shot for every destiny. The camera starts close on a snowy rooftop, the crow glides in, lands and picks up the walnut. As it looks around, the camera pulls back to show the city, then the crow flies off with the walnut. After a hold the scene fades and the game returns to the main menu.
   - **Ordinary:** dusk sky, the sun sinking behind the hills, snowfall, chimney smoke.
   - **Apocalypse:** red sky, black sun, a crimson rift, floating debris and anomaly particles, a bent violet lamp on the roof, and a low camera rumble every few seconds.
   - **Miracle:** fireworks, confetti, balloons drifting up out of the city, fairy lights, bunting and a decorated tree on the roof.
   - **Which city:** a full destiny ring always wins. Otherwise apocalypse and miracle are compared, and the higher one wins: disturbing the cat starts the apocalypse chain and tugging a balloon starts the miracle chain. When they are equal (neither chain started, or both), the city stays ordinary. "Leave" choices fill the ordinary ring but do not cancel a chain.

11. **Fire chain** (`scenes/map/fire_chain.gd`, see "The Fire Chain" in GAME_DESIGN.md): garland cables across the street (verlet ropes with blinking bulbs and PixelLab ornaments); the woken cat walks the cable over the side street, bats the garland and drops the cable onto the brick house; with the bus's snapped line it sets the house alight. The fire grows in stages; a fire engine and two firefighters come; the hydrant choice (Leave / Steal) decides whether the hose wins or the fire spreads to the next house and people flee in panic. The rider sits on the kerb in shock on the Leave-bag route. Checked with a scripted test of both hydrant options and 8 autopilot runs (all reached an ending: Steal gives Apocalypse, Leave gives Ordinary).

## Systems

| System | Where | Notes |
| --- | --- | --- |
| Crow controls | `scenes/map/street.gd` | WASD flight; fly down to land, A/D to walk, W to take off; flight shadow; E interacts, Q drops a carried errand item (E picks it up again) |
| Walnut and crow animation | `scenes/map/street.gd` | Sprite sheets loaded from `assets/walnut/manifest.json` and `assets/crow/manifest.json`; walnut follows the crow's beak frame by frame |
| Choice ring | `scenes/ui/choice_ring.gd` | One or two labels; arrows + Enter/Space, 1–2, or mouse; the "leave" option pushes Ordinary |
| Decision clock and HUD | `scenes/ui/character_frame_hud.gd` | 8 s clock, time slows to 5 %, grey time-stop effect, timeout counts as doing nothing (pushes Ordinary) |
| Destiny ring | `scenes/ui/shaders/destiny_ring.gdshader`, `destiny_crow.gdshader` | Three fills (Apocalypse, Ordinary, Miracle), six steps each; the crow icon takes the winning colour |
| Interaction outline | `scenes/map/outline.gdshader` | Flashing white outline; can mark only a region of a sprite sheet (the bag) |
| Screen shatter | `scenes/ui/shaders/shatter.gdshader` | Cracks, falling shards, black, then reload |
| Debug panel | `scenes/ui/debug_panel.gd` | F1 to show; T starts a test decision; +10 % per destiny; reset |
| Display | `project.godot` | Starts fullscreen; 480×270 world scaled up with sharp pixels |

## Content

- **Map:** the street the story plays on is the PixelLab **winter city map** (`assets/city/winter_city/`, 3600×432, seven districts): its ground, back row, 18 buildings, 67 props and 22 ambient animations (chimney smoke, swaying firs and signs, steam, icicle drip, bus-shelter flicker, overhead cables) are built into `scenes/map/street.tscn` from `level_layout.json` by `tools/build_winter_street.py`, shifted by (-234, -148) so the map's sidewalk is the GROUND line and its side street is the crossroad. Re-run the tool after changing the layout; it replaces every `wc_*` node. The walnut tree stands on the map's snowy knoll; the bus comes down the side street (its back-row house is cut out so the bus rises over the back street); the sewer grate is the map's own, at the kerb past the bus shelter; the pigeon chase crosses the town square (lamp, fountain, lamp, town hall, lamp, apartment roof) to the last roof. `scenes/map/winter_city.tscn` still shows the bare map with its parallax for reference.
- **Generated art:** `tools/gen_crossroad_art.py` draws the perspective cross road, the front-facing bus and the sewer ledge in the city palette into `assets/city/crossroad/`. `tools/gen_dog_art.py` drew the first balloon dog (brown terrier, red scarf) as `dog_sit`, `dog_look` and `dog_run` sheets in `assets/city/details/`: it sits wagging, looks up at the tugged balloon, hops, then trots along under it, always facing it, and runs off the way it floated. `tools/gen_balloon_art.py` draws that balloon (`assets/city/destiny/balloon_single.png`, red with a knot and string). Both are now replaced by PixelLab art (see Characters); re-running those two scripts would overwrite the new balloon.
- **Characters:** crow (37 animations and 8 directional flight loops), walnut (39 sheets), delivery rider (21 sheets plus a generated parked-bike frame), ginger cat and balloon dog from PixelLab in `assets/city/animals/` (64×64 cells, one row per sheet): the cat sleeps in a loop, half wakes once when the crow first comes near (`cat_wake`), gets up by playing `cat_lie_down` backwards and curls up by playing it forwards; the dog stands idle, looks up at the balloon (the last frames of `dog_notice`, balloon painted out) and trots (`dog_walk`). Six winter villagers (`assets/city/npc/<name>_walk.png`, one 16 or 17 frame stride of 48×64 at 20 fps, and `<name>_idle.png`) shown at 0.5 scale, about twice the crow's height.
- **Consequence art:** all 69 sheets from the animation brief are in `assets/consequences/` (named as the brief, `sheets.json` gives cell size, frames and play mode) and every one is used: granny pegging laundry on the burgundy balcony with her line, basket and fluttering shirts (shocked, reaching, giving up when a balloon carries a shirt off), the rider's bell, falling pizza box, flat-out pedalling, balloon purchase and balloon cycling loop, the family waving from lit windows, the slipping villager and his glowing walk and footprints, the passer-by petting the cat and her scarf, the artist and the four mural stages on the alley wall, the balloon seller (idle, offering, running after the dog, trudging off), the kids, the busker and his watchers, the pigeon set (chase, steal, flock landing, pecking, take-off), the cat (ears twitch, bolt through the paint, climb the alley's fire-escape ladder, knock the pot off the cafe balcony, glowing on a far roof, asleep by the last chimney), the dog (hide under the cart, jump at the balloon, run across in front of the bus, swipe the walnut), the new bus (skid frames and braking frames), the power cable that snaps with a fizzing end and sparks, flickering lamps, blinking fairy lights, the rolling cart, glowing skid marks and paw prints, balloon pop, pair and on-cable, and the dark chimney smoke. `dominoes.gd` places and plays them; `_sheet(sprite, name, fps)` and `_actor(...)` cut the strips by `sheets.json`.
- **Props in use:** front-facing bus, balloon cart, dog, glowing footprints, traffic lights, crossing sign, paint cans and splatter, sewer grate, steam, benches and street furniture.
- **Asset library already in the repo but unused:** rooftop building, destiny sets (crimson cracks, anomaly orb, bunting, fairy lights, festival stall), parallax variants for apocalypse, dusk and miracle, LUTs, fireworks and confetti effects, more animals (pigeon, sparrow), the side-view bus.

## Not built yet

| Design item | Status |
| --- | --- |
| Main menu (play, music and sound volume) | Play (click the walnut) and pause menu exist; no volume sliders |
| Opening cinematic (zoom out from the crow) | Built: the menu camera zooms out from the crow when Play is pressed |
| Mouse and the sewer section, both animal transitions | Crow-to-mouse transition up to the beam on the walnut; no mouse yet |
| Rooftop final scene with three city panoramas | Built; reached straight from the sewer reveal until the mouse section exists |
| Miracle chain (balloons, dog, crowd, celebration) | Only the first step (balloon tug, dog follows) |
| Apocalypse chain past the spilled paint | Only the first step (cat knocks the paint) |
| Visual and audio change as destiny shifts | Built in `scenes/map/destiny_fx.gd` (see "Destiny Feedback" in GAME_DESIGN.md): distant sound, trail, lamps, background layers, rooftops, villagers, snow, butterfly, bus changes, and ending marks on the menu tree (`user://endings_seen.cfg`, written when the crow takes the walnut on the pigeon-chase rooftop). Checked with screenshots of each effect, not by a keyboard playthrough |
| Other premature endings (obstacle collision, lost walnut, cat in the sewer, closing passage) | Not started; only the bus crash exists |
| Music and sound effects | P1 set wired on branch `audio-files-integrated`; see [AUDIO_PLAN.md](AUDIO_PLAN.md). Rooftop ambiences and P2 polish not generated |

## Known limits

- Nobody has played the rider sequence by keyboard yet. The automated driver flies at the crow's real speed, which showed that before the slow bag stretch a player could never reach the bag at all.
- The stoppie is the braking sheet tipped forward around the front tyre in code, not drawn frames. The lurch after a peck has no sound of its own.
- The bag can be pecked only before x 740, so the cat always lands next to the paint cans.
- The walnut's ground shadow shows only on the pavement line, not in the gutter.
- The balloon cart and crossroad were checked with an automated run (tug and leave, safe and crash), not by keyboard. Only the leave-the-bag path was driven through them.
- The bus has no sound yet; its warning is the traffic light, headlights and screen shake.
- The debug panel is still in `scenes/main.tscn`; remove it before shipping.
- The rooftop ending was checked by running it alone for each destiny (`godot --path . res://scenes/map/rooftop.tscn -- miracle`) and by a temporary jump from the street. It has not been reached by a full keyboard playthrough.
- After pulling new art, run `godot --headless --path . --import` (or open the editor) once, or the game stops on a missing `.ctex` file.
- The winter city map and all consequence sheets were checked in Godot 4.7.2 by playing each group of consequences on its own with screenshots (Wake, Pull, Peck, the Leave options, both bus passes, the four chase variants, the endings and the sewer steal), not by a full keyboard playthrough. Positions of a few one-off props (berry bushes) are within a few pixels of the map export.
- The brief's cat (32 px cells, drawn at 0.5) and the street cat (64 px cells, drawn at 0.4) are separate drawings; the woken cat switches to the brief's sheets once it gets up. The kids and the busker fade in beside the cart and the bakery because their sheets have no walk to arrive with.
