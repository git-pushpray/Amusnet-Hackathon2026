# Audio: music and sound effects

Status 2026-11-28, branch `audio-files-integrated`: P1 music and sound effects generated (ElevenLabs), picked, wired into the game. Checked headless (scripts load, audio self-check passes). **Nobody has listened to it in the game yet**: the picks were made by measurement, not by ear.

## Files

```
assets/audio/music/   4 picked tracks the game plays (mp3)
assets/audio/sfx/     20 picked sound effects the game plays (ogg; trimmed and levelled), plus the two
                      generated distant_*.wav sounds (python tools/gen_distant_sfx.py)
assets/audio/takes/   every generated take, untouched (77 mp3). Has a .gdignore, so Godot does not import it.
scenes/audio/audio.gd the `Audio` autoload (registered in project.godot)
```

To swap a pick: copy another take from `takes/` over the file in `music/` or `sfx/` with the same name (convert to ogg for sfx, or change the extension and keep the name; `audio.gd` loads every `.ogg` and `.wav` in `sfx/` by file name).

## Using it from gameplay code

```gdscript
Audio.sfx(&"crow_peck")             # one-shot, by file name in assets/audio/sfx/
Audio.loop(&"walnut_roll", true)    # start/stop a looping sound (walnut_roll, bus_engine)
Audio.volume(&"bus_engine", 0.6)    # 0..1
Audio.to_ending(&"miracle")         # 3 s crossfade from the main theme into an ending track
Audio.to_main()                     # back to the main theme
Audio.reset()                       # loops off + main theme; street.gd calls it in _ready()
hud.leading_destiny()               # character_frame_hud.gd: the ending to play; ties go to Ordinary
```

How it behaves:
- `Audio` is an autoload, so music keeps playing through `reload_current_scene()` (crash, restart) and in the pause menu.
- Crossfades run on real time (`delta / Engine.time_scale`, as the HUD does), so slow motion during a decision does not stretch them.
- Buses `Music` and `SFX` are created at start; the planned menu volume sliders can set `AudioServer.set_bus_volume_db()` on them.
- The main theme loops; the repeat starts at 12 s to skip its quiet intro. Endings play once.

## What is wired, and where

| Sound | Trigger |
| --- | --- |
| main theme | from game start (menu included) |
| ending track | `street.gd`, end of the run at the sewer beam: `Audio.to_ending(ring.hud.leading_destiny())`. **Interim**: move it to the rooftop scene once that exists |
| `ui_choice_open`, `ui_choice_pick` | `choice_ring.gd` `ask()`, `confirm()` |
| `destiny_apocalypse/ordinary/miracle` | `character_frame_hud.gd` `push_destiny()` (also fires on Leave and on timeout, which push Ordinary) |
| `crow_flap` | `street.gd` `_steer()`, on take-off |
| `crow_peck`, `crow_caw` | `street.gd` `_bird()`: the two pecking animations, the surprised reaction |
| `walnut_bounce`, `walnut_grate`, `walnut_roll` (loop) | `street.gd` `_nut()`: bounce and grate animations; roll loop on while a rolling animation plays |
| `bike_brake` | `_peck_bag()` |
| `cat_meow`, `paint_spill` | `_disturb_cat()` |
| `balloon_squeak`, `dog_bark` | `_tug_balloon()` |
| `bus_horn`, `bus_engine` (loop, swells with distance) | `_bus_pass()`; engine stops when the bus is gone or on a crash |
| `crash_boing`, `glass_shatter` | `_crash()` |
| `distant_apocalypse`, `distant_miracle` (quiet) | `destiny_fx.gd` `_on_pushed()`: each time a chain grows, 0.8 s before its consequence shows |

Not wired yet, because the scene is not built: the rooftop ending (move the ending trigger there), the mouse and sewer section, the menu volume sliders.

## Picks and why

Measured with librosa: tempo, key (chroma vs. Krumhansl profiles), loudness, silences, and for loops how well the end joins the start. All four music tracks came out at 80 BPM.

| Pick | Take | Reason |
| --- | --- | --- |
| music main | 4 | Only main take in D major at 80 BPM, the key the endings were written in. Best chroma match to all three endings. Takes 1-3 came out in D#, G and F major. Take 2 loops better but is in G. |
| music ordinary | 1 | D major, closest match to main (0.91), steady, no dead air at the end |
| music miracle | 3 | D major (0.97 confidence), close match to main (0.94) |
| music apocalypse | 4 | Best match to main (0.92). Starts after 1.4 s of silence, which `audio.gd` skips. Only take 2 is in minor, but it opens 11 dB quieter and matches poorly. |
| `walnut_roll` | 2 | Best loop seam (1 dB level jump) |
| `bus_engine` | 1 | Best loop seam (0.02 dB level jump), loudest |
| other sfx | see `assets/audio/takes/` names | No dead air at the start (so the sound lands on the action), loud enough, length closest to the request |

Picked: ui_choice_open 3, ui_choice_pick 2, destiny_apocalypse 1, destiny_ordinary 2, destiny_miracle 1, crow_flap 3, crow_peck 1, crow_caw 1, walnut_bounce 1, walnut_grate 1, bike_brake 3, cat_meow 1, paint_spill 1, balloon_squeak 1, dog_bark 1, bus_horn 2, crash_boing 3, glass_shatter 1.

Processing for `sfx/`: one-shots have leading silence trimmed (5 ms kept before the onset) and peak set to -3 dBFS; loops are untouched in time, peak -6 dBFS. Music files are copied unchanged; `audio.gd` evens out their loudness (miracle +2 dB, apocalypse +1.6 dB).

## Still to generate (P2)

Not generated yet. Model `eleven_text_to_sound_v3`; set `loop` on the loops. Drop the picked file into `assets/audio/sfx/<id>.ogg` and add the `Audio.sfx(&"<id>")` line.

| ID | Hook | Prompt |
| --- | --- | --- |
| `ui_start` | `main_menu.gd` `play()` | Soft magical chime with a tiny sleigh bell shimmer |
| `ui_tick` | `character_frame_hud.gd`, last 3 s of a decision, on digit change | Single soft clock tick, close-mic |
| `crow_land` | `street.gd` `_land()` and where `airborne = false` | Small bird landing on snow, soft crunch |
| `walnut_helmet` | `street.gd` story step 3, the knock on the helmet | Walnut bonking a plastic bike helmet, short hollow bonk |
| `walnut_rustle` | `street.gd` `shaking_on_branch`, `main_menu.gd` shake | Bare tree branch rustling, light, short |
| `bike_bell` | `street.gd` `_rider_wonders()`, resuming cycling | Bicycle bell ring, two dings |
| `light_click` | `street.gd` `_lamp()` | Traffic light relay click with a short beep |
| `bus_whoosh` | `street.gd` `_flick()` | Large vehicle passing close, air whoosh |
| `sewer_drip` (loop) | `street.gd` camera sinking into the sewer | Water dripping in a dark sewer tunnel, echo |
| `beam_reveal` | `street.gd` the beam lighting the walnut | Soft airy shimmer swell |
| `amb_winter_street` (loop) | from the start of the run | Quiet winter town ambience, light wind, distant footsteps in snow |
| `amb_sirens` (loop) | rooftop, Apocalypse | Distant emergency sirens across a city |
| `amb_celebration` (loop) | rooftop, Miracle | Distant crowd cheering with fireworks popping |
| `amb_evening` (loop) | rooftop, Ordinary | Calm evening city, distant traffic and birds |

The ElevenLabs flow "One Beat Early - P1 audio" holds every take and its prompt.

## Known limits

- Picks were made by measurement, not by ear. Listen to the leave, peck, tug, crash and safe routes and swap any that sound wrong.
- The main theme's last 2 s fade out before the loop restarts at 12 s, so a long run hears a short dip.
- The ending crossfade is not beat-synced; the tracks share key and tempo, so it should sit well, but it is unheard.
