# Sound pack P2: reference for wiring

Status 2026-11-28, branch `audio/p2-sound-pack`. Everything here is generated, picked and processed. **Nothing is wired into the game yet**, and nobody has listened to the picks in the game: they were chosen by measurement (key, onset, length, level, noise floor, loop seam). Plan: [SOUND_PLAN.md](SOUND_PLAN.md). Batch list and prompts: [SOUND_BATCH_P2.md](SOUND_BATCH_P2.md). Pick reasons: [SOUND_PICKS_P2.md](SOUND_PICKS_P2.md).

## What is in this branch

| Path | What |
|---|---|
| `assets/audio/sfx/<id>.ogg` | 84 new game-ready sounds, plus variants `<id>_2.ogg`, `<id>_3.ogg` (94 files). Trimmed, levelled, Vorbis |
| `assets/audio/music/chase.mp3` | New chase music (copied unchanged, like the P1 music) |
| `assets/audio/takes/<id>_<n>.mp3` | Every generated take, untouched (221 new). Folder has `.gdignore`; Godot ignores it. Swap a pick from here |
| `tools/audio_picks_p2.json` | Which take is the pick for each id, and processing options |
| `tools/process_audio.py` | Rebuilds `sfx/` and `music/` from the picks: `py -3 tools/process_audio.py` |
| `docs/SOUND_PACK_P2.md` | This file |

Godot creates the `.import` files the first time the editor opens the project.

## Levels and conventions

| Kind | Processing | Peak | Play at |
|---|---|---|---|
| One-shot | leading silence trimmed (5 ms kept), tail trimmed, 20 ms fade-out | -3 dBFS | 1.0 unless noted |
| Loop (`*_loop`) | untouched in time | -6 dBFS | per the table |
| Ambience (`amb_*`) | untouched in time | -12 dBFS | per the table; already quiet so it sits under music |
| Music | unchanged mp3 | as generated | via `MUSIC` in `audio.gd` |

Vorbis moved five peaks by 1-2 dB (feather_tear, ui_timeout, flowerpot_smash, zap, lights_on_cascade). Harmless.

## Changes `audio.gd` needs before these work as intended

`audio.gd` already loads every `.ogg` in `sfx/` by file name, so `Audio.sfx(&"<id>")` works today for one-shots. Four gaps:

1. **Loops.** Only names in `LOOPS` loop. Add every `amb_*` and `*_loop` id (or switch to that naming rule). Without this they play once and stop.
2. **Variants.** `<id>_2.ogg` currently loads as its own key `id_2`. Fold `<id>`, `<id>_2`, `<id>_3` into one `AudioStreamRandomizer` (Godot built-in, `random_pitch` about 1.06) so `Audio.sfx(&"<id>")` picks one at random. Ids with variants: crow_land, interact_ping, pigeon_coo, firework_burst, cat_paws, dog_paws, footsteps_snow, snowball_whoosh.
3. **Fades for loops.** `Audio.loop()` is on/off and `Audio.volume()` jumps. Destiny beds and ambience need a timed fade (reuse the music fade code).
4. **Chase music.** Add `chase` to `MUSIC` and set its stream to loop.

`Audio.reset()` must also stop every new loop on a restart.

## Placeholders this pack replaces

| Where | Now plays | Replace with |
|---|---|---|
| `dominoes.gd` `_c_peck_bell()` | `ui_choice_open` | `bell.mp3` from prototype01 (see SOUND_PLAN 6b), not in this pack |
| `dominoes.gd` `_c_wake_flowerpot()` | `glass_shatter` | `flowerpot_smash` |
| `dominoes.gd` `_c_cart_cable_short()` | `glass_shatter` | `spark_burst` + `balloon_pop` |
| `dominoes.gd` `_c_meet_balloon_pops()` | `crash_boing` | `balloon_pop` |
| `street.gd` `_brake_for_dog()` | `bike_brake` | `bus_brake_air` |
| `street.gd` `_snap_power_line()` | `glass_shatter` | `pole_clang` then `cable_snap`, then `cable_crackle_loop` on |
| `street.gd` `_crash()` tear | `crow_flap` | `feather_tear` + `fail_sting` |

Function names are from `main` as of 2026-11-28. Line numbers move, so grep the function name.

## Listen to these first

| Id | Why |
|---|---|
| `chase` | Came out in G major, not D. It sits next to D, but the crossfades in and out are unheard |
| `busker_loop` | Cut at 17.6 s to loop; check the loop point |
| `lost_walnut` | Pitch-shifted +2 semitones to D minor |
| `amb_destiny_miracle, amb_festival, kids_cheer_far` | Wordless voices; check against the no-words rule |
| `escalate_apocalypse` | Big brass swell; check it is not too loud over the music |

## Rank list

Best take first. Bold = in the game (`sfx/` or `music/`). Details per take in the next section.

| Id | 1st | 2nd | 3rd |
|---|---|---|---|
| `chase` | **2** | 1 |  |
| `busker_loop` | **2** | 1 |  |
| `amb_winter_street` | **1** | 2 |  |
| `amb_rooftop_wind` | **1** | 2 |  |
| `amb_sewer` | **2** | 1 |  |
| `amb_destiny_apocalypse` | **1** | 2 |  |
| `amb_destiny_miracle` | **1** | 2 |  |
| `amb_evening_calm` | **1** | 2 |  |
| `amb_festival` | **2** | 1 |  |
| `crow_wings_loop` | **1** | 2 |  |
| `bike_ride_loop` | **1** | 2 |  |
| `cable_crackle_loop` | **1** | 2 |  |
| `cat_purr_loop` | **1** | 2 |  |
| `ui_start` | **2** | 1 |  |
| `ui_tick` | **3** | 1 | 2 |
| `ui_timeout` | **2** | 1 |  |
| `interact_ping` | **1** | **2** | 3 |
| `hud_shatter` | **1** | 2 |  |
| `escalate_apocalypse` | **1** | 2 | 3 |
| `escalate_miracle` | **2** | 1 |  |
| `crow_land` | **3** | **2** | 1 |
| `crow_pickup` | **1** | 2 |  |
| `walnut_rustle` | **1** | 2 |  |
| `walnut_detach` | **2** | 1 |  |
| `walnut_land_snow` | **1** | 2 |  |
| `rider_crash` | **2** | 1 |  |
| `rider_getup` | **3** | 1 | 2 |
| `pedal_hard` | **1** | 3 | 2 |
| `footsteps_snow` | **1** | **3** | 2 |
| `door_open` | **3** | 2 | 1 |
| `door_close` | **2** | 3 | 1 |
| `pizza_handover` | **1** | 2 | 3 |
| `coin_pay` | **1** | 2 | 3 |
| `light_click` | **1** | 2 |  |
| `bus_brake_air` | **2** | 1 | 3 |
| `bus_skid` | **2** | 1 |  |
| `bus_whoosh` | **1** | 2 |  |
| `pole_clang` | **1** | 2 |  |
| `cable_snap` | **2** | 1 |  |
| `spark_burst` | **1** | 2 |  |
| `beam_reveal` | **1** | 2 |  |
| `balloon_pop` | **1** | 2 |  |
| `flowerpot_smash` | **2** | 1 |  |
| `pizza_box_burst` | **3** | 2 | 1 |
| `pigeons_land` | **3** | 2 | 1 |
| `pigeons_takeoff` | **3** | 2 | 1 |
| `pigeon_coo` | **2** | **1** | **3** |
| `pigeon_grab` | **2** | 3 | 1 |
| `window_glow` | **3** | 1 | 2 |
| `lights_on_cascade` | **2** | 1 | 3 |
| `power_down` | **2** | 1 | 3 |
| `firework_whistle` | **2** | 3 | 1 |
| `firework_burst` | **2** | **1** | **3** |
| `smoke_rumble` | **3** | 2 | 1 |
| `cat_stir` | **3** | 2 | 1 |
| `cat_paws` | **1** | **3** | 2 |
| `cans_clatter` | **2** | 3 | 1 |
| `spray_paint` | **1** | 2 | 3 |
| `mural_done` | **3** | 1 | 2 |
| `scarf_wind` | **2** | 1 | 3 |
| `cart_wobble` | **1** | 3 | 2 |
| `balloon_float` | **2** | 1 | 3 |
| `dog_paws` | **1** | **3** | 2 |
| `laundry_snag` | **3** | 1 | 2 |
| `kids_cheer_far` | **2** | 3 | 1 |
| `feather_tear` | **3** | 2 | 1 |
| `fail_sting` | **2** | 3 | 1 |
| `zap` | **3** | 1 | 2 |
| `lost_walnut` | **1** | 3 | 2 |
| `villager_slip` | **1** | 3 | 2 |
| `snowball_pack` | **1** | 2 | 3 |
| `snowball_whoosh` | **3** | **2** | 1 |
| `snowball_thud` | **2** | 1 | 3 |
| `snow_clump_fall` | **1** | 3 | 2 |
| `window_crack` | **1** | 3 | 2 |
| `snow_kick` | **2** | 1 |  |
| `baguette_snatch` | **3** | 1 | 2 |
| `crumbs_scatter` | **3** | 2 | 1 |
| `baguette_munch` | **2** | 1 |  |
| `coffee_splash` | **2** | 1 | 3 |
| `ice_freeze` | **2** | 3 | 1 |
| `cup_clink` | **3** | 1 | 2 |
| `coffee_sip` | **2** | 1 |  |
| `mitten_drop` | **1** | 3 | 2 |
| `crow_drop_item` | **3** | 1 | 2 |

## Every sound

Each entry: the game file, what it is for, where to call it, the prompt it was made from, and every take ranked. Rank 1 is the pick (reasoned, see SOUND_PICKS_P2.md); ranks after it are variants first, then the remaining takes by score (signal-to-noise, early onset, loop seam, key). To swap a pick: change `takes` in `tools/audio_picks_p2.json` and rerun the script.

### Music

#### `chase`

- **For:** Pigeon chase music, 160 BPM
- **File:** `music/chase.mp3` (60.00 s). Kind: music
- **Call:** Add to `audio.gd` `MUSIC` as `&"chase": ["res://assets/audio/music/chase.mp3", 0.0, 0.0]`; `Audio.play_music(&"chase")` in `street.gd` `_pigeons_steals()`; `_rooftop()` already crossfades to the ending
- **Note:** G major, not D. Set `loop = true` on the stream. Listen before demo
- **Prompt:** Playful, urgent instrumental Christmas chase in D major at 160 BPM. Fast pizzicato strings, staccato celesta runs, sleigh bells on every beat, brushed snare and a bouncing tuba bass line. Mischievous and breathless, steady high energy, no big ending.
- **Takes, ranked:**
  1. `takes/chase_2.mp3` (pick): 60.0 s, sound at 0.02-57.97 s, peak -2.1 dB, noise floor -23.2 dB, key Gmaj (0.83)
  2. `takes/chase_1.mp3` (alternate): 60.0 s, sound at 0.00-59.61 s, peak -2.3 dB, noise floor -21.7 dB, key Cmaj (0.88)

### Ambience beds and state loops

#### `busker_loop`

- **For:** Busker's guitar, diegetic street music
- **File:** `sfx/busker_loop.ogg` (17.60 s). Kind: loop, cut at 17.6 s
- **Call:** `dominoes.gd` `_c_pull_busker()`: `Audio.loop(&"busker_loop", true)`, volume by crow distance; stop on Steal (ROADMAP 2.5)
- **Note:** D major, 80 BPM, cut at 17.6 s to loop. Check the loop point by ear
- **Prompt:** Solo acoustic guitar Christmas busking tune in D major at 80 BPM, fingerpicked, warm and cheerful, loops cleanly
- **Takes, ranked:**
  1. `takes/busker_loop_2.mp3` (pick): 20.0 s, sound at 0.00-17.63 s, peak -2.8 dB, noise floor -35.8 dB, seam 46.3 dB, key Dmaj (0.90)
  2. `takes/busker_loop_1.mp3` (alternate): 20.0 s, sound at 0.00-20.00 s, peak -0.6 dB, noise floor -20.8 dB, seam 2.0 dB, key Dmaj (0.94)

#### `amb_winter_street`

- **For:** Base street ambience
- **File:** `sfx/amb_winter_street.ogg` (15.00 s). Kind: amb
- **Call:** `street.gd` `_ready()` after `Audio.reset()`: loop on at 0.5; fade to 0 when the camera sinks into the sewer
- **Prompt:** Quiet winter town ambience, soft wind, distant footsteps crunching in snow, far-off muffled traffic
- **Takes, ranked:**
  1. `takes/amb_winter_street_1.mp3` (pick): 15.0 s, sound at 0.00-15.00 s, peak -23.9 dB, noise floor -43.3 dB, seam 0.4 dB
  2. `takes/amb_winter_street_2.mp3` (alternate): 15.0 s, sound at 0.00-15.00 s, peak -30.1 dB, noise floor -46.5 dB, seam 0.2 dB

#### `amb_rooftop_wind`

- **For:** Wind over roofs
- **File:** `sfx/amb_rooftop_wind.ogg` (15.00 s). Kind: amb
- **Call:** Pigeon chase and `_rooftop()`, 0.6
- **Prompt:** Cold wind over rooftops, soft gusts, faint chimney whistle
- **Takes, ranked:**
  1. `takes/amb_rooftop_wind_1.mp3` (pick): 15.0 s, sound at 0.00-15.00 s, peak -24.5 dB, noise floor -48.1 dB, seam 0.9 dB
  2. `takes/amb_rooftop_wind_2.mp3` (alternate): 15.0 s, sound at 0.00-15.00 s, peak -25.1 dB, noise floor -52.5 dB, seam 1.5 dB

#### `amb_sewer`

- **For:** Sewer drips and echo
- **File:** `sfx/amb_sewer.ogg` (15.00 s). Kind: amb
- **Call:** `street.gd` `_story` step 7 (camera sinks), 0.7; mouse scene later
- **Prompt:** Dark sewer tunnel, slow water drips with echo, low trickle, distant pipe hum
- **Takes, ranked:**
  1. `takes/amb_sewer_2.mp3` (pick): 15.0 s, sound at 0.00-15.00 s, peak -29.7 dB, noise floor -62.8 dB, seam 1.7 dB
  2. `takes/amb_sewer_1.mp3` (alternate): 15.0 s, sound at 0.18-14.95 s, peak -16.4 dB, noise floor -60.6 dB, seam 13.7 dB

#### `amb_destiny_apocalypse`

- **For:** Distant sirens and rumble: audible Apocalypse drift
- **File:** `sfx/amb_destiny_apocalypse.ogg` (15.00 s). Kind: amb
- **Call:** Loop from run start at volume 0; each Apocalypse consequence sets volume = count / 18 (max 0.6). Rooftop Apocalypse: 0.9
- **Note:** Core of the butterfly-effect demo
- **Prompt:** Distant city unrest: far-off emergency sirens, low rumble, a dog barking far away
- **Takes, ranked:**
  1. `takes/amb_destiny_apocalypse_1.mp3` (pick): 15.0 s, sound at 0.00-15.00 s, peak -25.3 dB, noise floor -48.1 dB, seam 0.3 dB
  2. `takes/amb_destiny_apocalypse_2.mp3` (alternate): 15.0 s, sound at 0.00-15.00 s, peak -17.5 dB, noise floor -46.5 dB, seam 0.4 dB

#### `amb_destiny_miracle`

- **For:** Distant bells, brass, wordless crowd: audible Miracle drift
- **File:** `sfx/amb_destiny_miracle.ogg` (15.00 s). Kind: amb
- **Call:** Same rule for Miracle. Rooftop Miracle: 0.9
- **Note:** Contains wordless crowd voices (no-words rule: distant only)
- **Prompt:** Distant festive town: far-off church bells, a brass band, wordless crowd cheering
- **Takes, ranked:**
  1. `takes/amb_destiny_miracle_1.mp3` (pick): 15.0 s, sound at 0.00-15.00 s, peak -21.3 dB, noise floor -47.6 dB, seam 0.3 dB
  2. `takes/amb_destiny_miracle_2.mp3` (alternate): 15.0 s, sound at 0.00-15.00 s, peak -8.3 dB, noise floor -47.1 dB, seam 1.4 dB

#### `amb_evening_calm`

- **For:** Calm evening city
- **File:** `sfx/amb_evening_calm.ogg` (15.00 s). Kind: amb
- **Call:** Rooftop when the ending is Ordinary, 0.8
- **Prompt:** Calm evening city, distant traffic hum, a few birds, soft wind
- **Takes, ranked:**
  1. `takes/amb_evening_calm_1.mp3` (pick): 15.0 s, sound at 0.00-15.00 s, peak -27.9 dB, noise floor -44.6 dB, seam 0.7 dB
  2. `takes/amb_evening_calm_2.mp3` (alternate): 15.0 s, sound at 0.00-15.00 s, peak -29.1 dB, noise floor -44.1 dB, seam 1.7 dB

#### `amb_festival`

- **For:** Festive street bed
- **File:** `sfx/amb_festival.ogg` (15.00 s). Kind: amb
- **Call:** `dominoes.gd` `_c_pull_festival()`, 0.5
- **Note:** Wordless chatter
- **Prompt:** Festive street: string lights buzzing softly, crowd chatter without words, clinking cups
- **Takes, ranked:**
  1. `takes/amb_festival_2.mp3` (pick): 15.0 s, sound at 0.00-15.00 s, peak -19.7 dB, noise floor -43.7 dB, seam 0.3 dB
  2. `takes/amb_festival_1.mp3` (alternate): 15.0 s, sound at 0.01-14.99 s, peak -9.8 dB, noise floor -44.1 dB, seam 0.1 dB

#### `crow_wings_loop`

- **For:** Crow wingbeats while flying
- **File:** `sfx/crow_wings_loop.ogg` (15.00 s). Kind: loop
- **Call:** `street.gd` `_steer()`: on while `airborne`, volume by speed; off on landing
- **Prompt:** Steady bird wingbeats, medium crow, soft air, seamless
- **Takes, ranked:**
  1. `takes/crow_wings_loop_1.mp3` (pick): 15.0 s, sound at 0.00-14.99 s, peak -20.1 dB, noise floor -53.2 dB, seam 0.1 dB
  2. `takes/crow_wings_loop_2.mp3` (alternate): 15.0 s, sound at 0.00-15.00 s, peak -20.6 dB, noise floor -53.8 dB, seam 0.6 dB

#### `bike_ride_loop`

- **For:** Rider pedalling on snow
- **File:** `sfx/bike_ride_loop.ogg` (15.00 s). Kind: loop
- **Call:** On while the rider moves; volume by distance to camera
- **Prompt:** Bicycle riding on a snowy street, soft chain ticking and tyres crunching
- **Takes, ranked:**
  1. `takes/bike_ride_loop_1.mp3` (pick): 15.0 s, sound at 0.00-15.00 s, peak -15.0 dB, noise floor -46.9 dB, seam 0.3 dB
  2. `takes/bike_ride_loop_2.mp3` (alternate): 15.0 s, sound at 0.00-15.00 s, peak -15.1 dB, noise floor -47.8 dB, seam 0.3 dB

#### `cable_crackle_loop`

- **For:** Live cable fizz (hazard telegraph)
- **File:** `sfx/cable_crackle_loop.ogg` (15.00 s). Kind: loop
- **Call:** `street.gd` `_snap_power_line()`: on after the snap, volume by crow distance (ROADMAP 4.4)
- **Note:** Source very quiet; normalised to -6 dBFS
- **Prompt:** Live electric cable fizzing and crackling
- **Takes, ranked:**
  1. `takes/cable_crackle_loop_1.mp3` (pick): 15.0 s, sound at 0.00-15.00 s, peak -38.7 dB, noise floor -52.0 dB, seam 1.1 dB
  2. `takes/cable_crackle_loop_2.mp3` (alternate): 15.0 s, sound at 4.35-10.50 s, peak -1.6 dB, noise floor -54.7 dB, seam 0.3 dB

#### `cat_purr_loop`

- **For:** Cat purring
- **File:** `sfx/cat_purr_loop.ogg` (15.00 s). Kind: loop
- **Call:** `_c_cat_petted_scarf()`; cat timeout vignette (2 s); `_c_cat_on_chimney()` quiet
- **Prompt:** Cat purring softly, close-mic
- **Takes, ranked:**
  1. `takes/cat_purr_loop_1.mp3` (pick): 15.0 s, sound at 0.00-15.00 s, peak -20.4 dB, noise floor -48.1 dB, seam 0.1 dB
  2. `takes/cat_purr_loop_2.mp3` (alternate): 15.0 s, sound at 0.00-15.00 s, peak -20.6 dB, noise floor -52.9 dB, seam 0.6 dB

### UI and HUD

#### `ui_start`

- **For:** Menu start chime
- **File:** `sfx/ui_start.ogg` (2.18 s). Kind: oneshot
- **Call:** `main_menu.gd` `play()`
- **Prompt:** Soft magical chime with a tiny sleigh bell shimmer, rising
- **Takes, ranked:**
  1. `takes/ui_start_2.mp3` (pick): 3.0 s, sound at 0.13-1.57 s, peak -15.1 dB, noise floor -88.3 dB, key Gmaj (0.79)
  2. `takes/ui_start_1.mp3` (alternate): 3.0 s, sound at 0.13-1.46 s, peak -19.9 dB, noise floor -74.2 dB, key Gmaj (0.72)

#### `ui_tick`

- **For:** Decision timer tick, last 3 s
- **File:** `sfx/ui_tick.ogg` (0.48 s). Kind: oneshot
- **Call:** `character_frame_hud.gd` `_show_time()`, on each digit change while under 3 s
- **Note:** Plays often; keep quiet (0.5)
- **Prompt:** Single soft clock tick, close-mic
- **Takes, ranked:**
  1. `takes/ui_tick_3.mp3` (pick): 0.5 s, sound at 0.11-0.47 s, peak -19.4 dB, noise floor -55.7 dB
  2. `takes/ui_tick_1.mp3` (alternate): 0.5 s, sound at 0.00-0.48 s, peak -37.3 dB, noise floor -55.4 dB
  3. `takes/ui_tick_2.mp3` (alternate): 0.5 s, sound at 0.00-0.48 s, peak -46.0 dB, noise floor -58.8 dB

#### `ui_timeout`

- **For:** Choice ring timed out
- **File:** `sfx/ui_timeout.ogg` (1.42 s). Kind: oneshot
- **Call:** `dominoes.gd` `chosen()` timeout branch, just before the existing `destiny_ordinary`
- **Note:** Quiet source; peak 2 dB under target
- **Prompt:** Soft fizzle, like a candle snuffed
- **Takes, ranked:**
  1. `takes/ui_timeout_2.mp3` (pick): 1.5 s, sound at 0.08-1.48 s, peak -37.6 dB, noise floor -62.5 dB
  2. `takes/ui_timeout_1.mp3` (alternate): 1.5 s, sound at 0.01-1.48 s, peak -38.0 dB, noise floor -62.5 dB

#### `interact_ping`

- **For:** An outlined optional interaction became available
- **File:** `sfx/interact_ping.ogg` (2.00 s), `sfx/interact_ping_2.ogg` (1.71 s). Kind: oneshot
- **Call:** Wherever an outline turns `active` (cat, cart, bag, later villagers/props); once per activation
- **Note:** Variant `_2` exists; B6, in D major
- **Prompt:** Very soft twinkle, single celesta note with shimmer
- **Takes, ranked:**
  1. `takes/interact_ping_1.mp3` (pick): 2.0 s, sound at 0.01-0.64 s, peak -17.7 dB, noise floor -81.9 dB, key Gmaj (0.51)
  2. `takes/interact_ping_2.mp3` (variant): 2.0 s, sound at 0.05-0.89 s, peak -13.7 dB, noise floor -76.3 dB, key Gmin (0.55)
  3. `takes/interact_ping_3.mp3` (alternate): 3.0 s, sound at 0.17-1.28 s, peak -22.6 dB, noise floor -87.8 dB, key Gmin (0.65)

#### `hud_shatter`

- **For:** HUD ring breaks during the ending takeover
- **File:** `sfx/hud_shatter.ogg` (3.35 s). Kind: oneshot
- **Call:** `character_frame_hud.gd` `_update_takeover()` at the shatter moment
- **Prompt:** Magical glass ring breaking into tinkling shards, soft
- **Takes, ranked:**
  1. `takes/hud_shatter_1.mp3` (pick): 4.0 s, sound at 0.62-2.92 s, peak -15.7 dB, noise floor -87.4 dB, key Gmin (0.52)
  2. `takes/hud_shatter_2.mp3` (alternate): 3.0 s, sound at 0.35-1.61 s, peak -9.5 dB, noise floor -87.2 dB, key Cmin (0.67)

#### `escalate_apocalypse`

- **For:** Destiny threshold sting, Apocalypse
- **File:** `sfx/escalate_apocalypse.ogg` (5.31 s). Kind: oneshot
- **Call:** `dominoes.gd`: when the Apocalypse consequence count reaches 10 and 18 (ROADMAP 1.7). 18: volume 1.0, 10: 0.8
- **Note:** B-flat major: belongs to D minor (apocalypse track key)
- **Prompt:** Deep ominous low brass swell with a cracking rumble
- **Takes, ranked:**
  1. `takes/escalate_apocalypse_1.mp3` (pick): 6.0 s, sound at 0.12-3.87 s, peak -4.6 dB, noise floor -70.6 dB, key A#maj (0.77)
  2. `takes/escalate_apocalypse_2.mp3` (alternate): 6.0 s, sound at 0.08-4.18 s, peak -13.1 dB, noise floor -87.2 dB, key Gmin (0.54)
  3. `takes/escalate_apocalypse_3.mp3` (alternate): 6.0 s, sound at 0.08-3.95 s, peak -3.6 dB, noise floor -68.0 dB, key Gmaj (0.91)

#### `escalate_miracle`

- **For:** Destiny threshold sting, Miracle
- **File:** `sfx/escalate_miracle.ogg` (2.39 s). Kind: oneshot
- **Call:** Same as above for Miracle
- **Note:** G major
- **Prompt:** Bright rising glockenspiel and sleigh bell swell
- **Takes, ranked:**
  1. `takes/escalate_miracle_2.mp3` (pick): 3.0 s, sound at 0.01-1.31 s, peak -9.9 dB, noise floor -81.3 dB, key Gmaj (0.72)
  2. `takes/escalate_miracle_1.mp3` (alternate): 3.0 s, sound at 0.00-1.18 s, peak -7.5 dB, noise floor -85.0 dB, key Emin (0.78)

### Crow and walnut

#### `crow_land`

- **For:** Crow lands on snow
- **File:** `sfx/crow_land.ogg` (1.75 s), `sfx/crow_land_2.ogg` (1.84 s). Kind: oneshot
- **Call:** `street.gd` `_land()` and every `airborne = false`
- **Note:** Variant `_2`
- **Prompt:** Small bird landing on snow, soft crunch
- **Takes, ranked:**
  1. `takes/crow_land_3.mp3` (pick): 2.0 s, sound at 0.43-1.43 s, peak -6.5 dB, noise floor -64.1 dB
  2. `takes/crow_land_2.mp3` (variant): 2.0 s, sound at 0.37-1.80 s, peak -18.5 dB, noise floor -65.1 dB
  3. `takes/crow_land_1.mp3` (alternate): 2.0 s, sound at 0.35-1.81 s, peak -15.2 dB, noise floor -66.8 dB

#### `crow_pickup`

- **For:** Crow grabs the walnut
- **File:** `sfx/crow_pickup.ogg` (0.48 s). Kind: oneshot
- **Call:** Rooftop pickup in `_rooftop()`, any walnut grab
- **Prompt:** Beak grabbing a walnut, short hollow click
- **Takes, ranked:**
  1. `takes/crow_pickup_1.mp3` (pick): 0.5 s, sound at 0.03-0.28 s, peak -11.1 dB, noise floor -63.8 dB
  2. `takes/crow_pickup_2.mp3` (alternate): 0.5 s, sound at 0.18-0.43 s, peak -20.1 dB, noise floor -95.7 dB

#### `walnut_rustle`

- **For:** Branch shaking with the walnut
- **File:** `sfx/walnut_rustle.ogg` (2.85 s). Kind: oneshot
- **Call:** `shaking_on_branch` animation; `main_menu.gd` walnut shake
- **Prompt:** Bare tree branch rustling, light, short
- **Takes, ranked:**
  1. `takes/walnut_rustle_1.mp3` (pick): 3.0 s, sound at 0.53-2.39 s, peak -13.5 dB, noise floor -62.7 dB
  2. `takes/walnut_rustle_2.mp3` (alternate): 3.0 s, sound at 0.03-2.64 s, peak -23.4 dB, noise floor -58.8 dB

#### `walnut_detach`

- **For:** Twig snap as the walnut comes loose
- **File:** `sfx/walnut_detach.ogg` (0.33 s). Kind: oneshot
- **Call:** `_story` step 2 `detaching`
- **Prompt:** Small dry twig snapping. Skip if the "One Small Landing" take can be downloaded
- **Takes, ranked:**
  1. `takes/walnut_detach_2.mp3` (pick): 0.5 s, sound at 0.03-0.10 s, peak -9.5 dB, noise floor -81.6 dB
  2. `takes/walnut_detach_1.mp3` (alternate): 1.0 s, sound at 0.05-0.27 s, peak -24.5 dB, noise floor -86.5 dB

#### `walnut_land_snow`

- **For:** Walnut lands in snow
- **File:** `sfx/walnut_land_snow.ogg` (1.00 s). Kind: oneshot
- **Call:** Any walnut landing on snow (not pavement: that stays `walnut_bounce`)
- **Prompt:** Walnut dropping into soft snow, muffled thud
- **Takes, ranked:**
  1. `takes/walnut_land_snow_1.mp3` (pick): 1.0 s, sound at 0.42-0.55 s, peak -15.8 dB, noise floor -74.1 dB
  2. `takes/walnut_land_snow_2.mp3` (alternate): 2.0 s, sound at 0.37-1.59 s, peak -7.0 dB, noise floor -73.6 dB

### Rider, bike and delivery

#### `rider_crash`

- **For:** Rider and bike tip into the snow
- **File:** `sfx/rider_crash.ogg` (2.76 s). Kind: oneshot
- **Call:** `_story` step 3 crash
- **Prompt:** Bicycle tipping over into snow, cartoon clatter, metal rattle, soft whump
- **Takes, ranked:**
  1. `takes/rider_crash_2.mp3` (pick): 3.0 s, sound at 1.37-2.25 s, peak -12.9 dB, noise floor -67.9 dB
  2. `takes/rider_crash_1.mp3` (alternate): 3.0 s, sound at 0.60-2.69 s, peak -21.7 dB, noise floor -65.8 dB

#### `rider_getup`

- **For:** Rider brushes off snow
- **File:** `sfx/rider_getup.ogg` (3.00 s). Kind: oneshot
- **Call:** `_story` step 3 getting up
- **Prompt:** Someone brushing snow off a coat, cloth rustle
- **Takes, ranked:**
  1. `takes/rider_getup_3.mp3` (pick): 3.0 s, sound at 0.10-2.97 s, peak -20.4 dB, noise floor -56.3 dB
  2. `takes/rider_getup_1.mp3` (alternate): 4.0 s, sound at 0.08-3.79 s, peak -24.2 dB, noise floor -61.5 dB
  3. `takes/rider_getup_2.mp3` (alternate): 3.0 s, sound at 0.21-2.95 s, peak -20.7 dB, noise floor -56.9 dB

#### `pedal_hard`

- **For:** Rider pedals hard
- **File:** `sfx/pedal_hard.ogg` (4.85 s). Kind: oneshot
- **Call:** `_c_peck_late_rider()`
- **Prompt:** Bicycle pedalled fast, chain whirring up
- **Takes, ranked:**
  1. `takes/pedal_hard_1.mp3` (pick): 5.0 s, sound at 0.39-4.72 s, peak -20.7 dB, noise floor -62.8 dB
  2. `takes/pedal_hard_3.mp3` (alternate): 5.0 s, sound at 0.20-4.70 s, peak -25.9 dB, noise floor -63.6 dB
  3. `takes/pedal_hard_2.mp3` (alternate): 5.0 s, sound at 0.33-4.67 s, peak -25.0 dB, noise floor -64.6 dB

#### `footsteps_snow`

- **For:** One footstep in snow
- **File:** `sfx/footsteps_snow.ogg` (1.36 s), `sfx/footsteps_snow_2.ogg` (1.92 s). Kind: oneshot
- **Call:** `_deliver_pizza()` walk, `_c_cart_seller_walks()`, villagers
- **Note:** Variant `_2`; play per step
- **Prompt:** Single footstep crunching in fresh snow
- **Takes, ranked:**
  1. `takes/footsteps_snow_1.mp3` (pick): 2.0 s, sound at 0.22-1.11 s, peak -11.0 dB, noise floor -87.2 dB
  2. `takes/footsteps_snow_3.mp3` (variant): 2.0 s, sound at 0.23-1.36 s, peak -14.3 dB, noise floor -65.7 dB
  3. `takes/footsteps_snow_2.mp3` (alternate): 2.0 s, sound at 0.13-1.79 s, peak -20.4 dB, noise floor -64.0 dB

#### `door_open`

- **For:** Front door opens
- **File:** `sfx/door_open.ogg` (3.68 s). Kind: oneshot
- **Call:** `_deliver_pizza()`; doorbell later (2.6)
- **Prompt:** Old wooden front door opening, creak, latch click
- **Takes, ranked:**
  1. `takes/door_open_3.mp3` (pick): 4.0 s, sound at 0.09-3.32 s, peak -7.8 dB, noise floor -65.2 dB
  2. `takes/door_open_2.mp3` (alternate): 4.0 s, sound at 0.03-3.43 s, peak -8.3 dB, noise floor -69.0 dB
  3. `takes/door_open_1.mp3` (alternate): 4.0 s, sound at 0.10-3.45 s, peak -10.2 dB, noise floor -69.8 dB

#### `door_close`

- **For:** Front door closes
- **File:** `sfx/door_close.ogg` (2.23 s). Kind: oneshot
- **Call:** `_deliver_pizza()`
- **Prompt:** Wooden front door closing softly, latch
- **Takes, ranked:**
  1. `takes/door_close_2.mp3` (pick): 3.0 s, sound at 1.28-1.64 s, peak -10.3 dB, noise floor -78.8 dB
  2. `takes/door_close_3.mp3` (alternate): 3.0 s, sound at 1.56-1.96 s, peak -6.8 dB, noise floor -78.4 dB
  3. `takes/door_close_1.mp3` (alternate): 3.0 s, sound at 1.28-1.75 s, peak -10.7 dB, noise floor -73.8 dB

#### `pizza_handover`

- **For:** Pizza box handed over
- **File:** `sfx/pizza_handover.ogg` (2.78 s). Kind: oneshot
- **Call:** `_deliver_pizza()`
- **Note:** Quiet source
- **Prompt:** Cardboard pizza box handed over, soft slide
- **Takes, ranked:**
  1. `takes/pizza_handover_1.mp3` (pick): 3.0 s, sound at 0.23-2.87 s, peak -31.2 dB, noise floor -70.1 dB
  2. `takes/pizza_handover_2.mp3` (alternate): 3.0 s, sound at 0.27-2.84 s, peak -31.7 dB, noise floor -73.2 dB
  3. `takes/pizza_handover_3.mp3` (alternate): 3.0 s, sound at 0.20-2.92 s, peak -30.9 dB, noise floor -66.6 dB

#### `coin_pay`

- **For:** Coins paid
- **File:** `sfx/coin_pay.ogg` (1.36 s). Kind: oneshot
- **Call:** `_c_bag_buys_balloon()`; cart timeout vignette
- **Prompt:** Two coins dropped into a palm, clink
- **Takes, ranked:**
  1. `takes/coin_pay_1.mp3` (pick): 2.0 s, sound at 0.66-0.89 s, peak -7.2 dB, noise floor -66.9 dB
  2. `takes/coin_pay_2.mp3` (alternate): 2.0 s, sound at 0.78-1.08 s, peak -5.0 dB, noise floor -66.0 dB
  3. `takes/coin_pay_3.mp3` (alternate): 2.0 s, sound at 0.67-0.89 s, peak -6.5 dB, noise floor -65.1 dB

### Crossroad and bus

#### `light_click`

- **For:** Traffic light changes
- **File:** `sfx/light_click.ogg` (1.46 s). Kind: oneshot
- **Call:** `street.gd` `_lamp()`, each change; junction box timeout
- **Prompt:** Traffic light relay click with a short beep
- **Takes, ranked:**
  1. `takes/light_click_1.mp3` (pick): 1.5 s, sound at 0.03-0.77 s, peak -20.6 dB, noise floor -68.3 dB
  2. `takes/light_click_2.mp3` (alternate): 2.0 s, sound at 0.08-1.93 s, peak -27.6 dB, noise floor -58.8 dB

#### `bus_brake_air`

- **For:** Bus air brakes
- **File:** `sfx/bus_brake_air.ogg` (5.67 s). Kind: oneshot
- **Call:** `_brake_for_dog()`: replaces the `bike_brake` PLACEHOLDER
- **Prompt:** City bus air brakes hissing and squealing to a stop
- **Takes, ranked:**
  1. `takes/bus_brake_air_2.mp3` (pick): 6.0 s, sound at 0.35-5.48 s, peak -9.4 dB, noise floor -51.1 dB
  2. `takes/bus_brake_air_1.mp3` (alternate): 6.0 s, sound at 0.31-5.57 s, peak -5.0 dB, noise floor -42.6 dB
  3. `takes/bus_brake_air_3.mp3` (alternate): 6.0 s, sound at 0.19-5.65 s, peak -19.9 dB, noise floor -54.7 dB

#### `bus_skid`

- **For:** Bus skids on ice
- **File:** `sfx/bus_skid.ogg` (4.68 s). Kind: oneshot
- **Call:** `_c_wake_bus_skid()` path in `_bus_pass()`; `meet_ice_spin` later
- **Prompt:** Heavy bus tyres skidding on ice, long squeal
- **Takes, ranked:**
  1. `takes/bus_skid_2.mp3` (pick): 5.0 s, sound at 1.81-3.51 s, peak -1.3 dB, noise floor -57.0 dB
  2. `takes/bus_skid_1.mp3` (alternate): 6.0 s, sound at 1.37-2.64 s, peak -1.6 dB, noise floor -51.9 dB

#### `bus_whoosh`

- **For:** Bus rushes past
- **File:** `sfx/bus_whoosh.ogg` (3.60 s). Kind: oneshot
- **Call:** `_flick()` and each bus pass
- **Prompt:** Large vehicle passing close, rush of air
- **Takes, ranked:**
  1. `takes/bus_whoosh_1.mp3` (pick): 4.0 s, sound at 0.76-2.97 s, peak -14.1 dB, noise floor -65.7 dB
  2. `takes/bus_whoosh_2.mp3` (alternate): 4.0 s, sound at 1.11-2.65 s, peak -4.9 dB, noise floor -61.7 dB

#### `pole_clang`

- **For:** Bus clips the pole
- **File:** `sfx/pole_clang.ogg` (2.25 s). Kind: oneshot
- **Call:** `_snap_power_line()`, before `cable_snap`
- **Prompt:** Heavy vehicle clipping a metal pole, deep clang
- **Takes, ranked:**
  1. `takes/pole_clang_1.mp3` (pick): 3.0 s, sound at 0.10-0.44 s, peak -3.2 dB, noise floor -71.6 dB
  2. `takes/pole_clang_2.mp3` (alternate): 3.0 s, sound at 0.22-0.75 s, peak -1.5 dB, noise floor -70.9 dB

#### `cable_snap`

- **For:** Power cable snaps
- **File:** `sfx/cable_snap.ogg` (1.79 s). Kind: oneshot
- **Call:** `_snap_power_line()`: replaces the `glass_shatter` PLACEHOLDER
- **Prompt:** Thick power cable snapping, whip crack with electric pop
- **Takes, ranked:**
  1. `takes/cable_snap_2.mp3` (pick): 3.0 s, sound at 0.34-0.61 s, peak -5.6 dB, noise floor -71.6 dB
  2. `takes/cable_snap_1.mp3` (alternate): 3.0 s, sound at 0.47-0.73 s, peak -6.4 dB, noise floor -71.6 dB

#### `spark_burst`

- **For:** Electric sparks
- **File:** `sfx/spark_burst.ogg` (1.42 s). Kind: oneshot
- **Call:** `dominoes.gd` `_sparks()`, `_c_cart_cable_short()`
- **Prompt:** Electric sparks bursting, short zap and crackle
- **Takes, ranked:**
  1. `takes/spark_burst_1.mp3` (pick): 2.0 s, sound at 0.00-0.94 s, peak -11.9 dB, noise floor -68.2 dB
  2. `takes/spark_burst_2.mp3` (alternate): 2.0 s, sound at 0.13-1.07 s, peak -7.4 dB, noise floor -86.9 dB

#### `beam_reveal`

- **For:** Light beam finds the walnut in the sewer
- **File:** `sfx/beam_reveal.ogg` (3.34 s). Kind: oneshot
- **Call:** `_story` step 7 beam
- **Note:** G major
- **Prompt:** Soft airy shimmer swell
- **Takes, ranked:**
  1. `takes/beam_reveal_1.mp3` (pick): 4.0 s, sound at 0.23-2.40 s, peak -14.9 dB, noise floor -81.7 dB, key Gmaj (0.73)
  2. `takes/beam_reveal_2.mp3` (alternate): 4.0 s, sound at 0.12-2.64 s, peak -25.8 dB, noise floor -86.1 dB, key Gmaj (0.80)

### Destiny consequences

#### `balloon_pop`

- **For:** Balloon pops
- **File:** `sfx/balloon_pop.ogg` (0.79 s). Kind: oneshot
- **Call:** `_c_meet_balloon_pops()` (replaces `crash_boing` PLACEHOLDER), `_c_cart_cable_short()` (with `spark_burst`, replaces `glass_shatter`)
- **Prompt:** Rubber balloon popping, sharp, cartoon
- **Takes, ranked:**
  1. `takes/balloon_pop_1.mp3` (pick): 1.0 s, sound at 0.00-0.28 s, peak -13.8 dB, noise floor -81.3 dB
  2. `takes/balloon_pop_2.mp3` (alternate): 1.0 s, sound at 0.00-0.39 s, peak -18.8 dB, noise floor -59.4 dB

#### `flowerpot_smash`

- **For:** Flowerpot smashes
- **File:** `sfx/flowerpot_smash.ogg` (1.96 s). Kind: oneshot
- **Call:** `_c_wake_flowerpot()`: replaces the `glass_shatter` PLACEHOLDER
- **Prompt:** Terracotta flower pot smashing on pavement, cartoon crunch
- **Takes, ranked:**
  1. `takes/flowerpot_smash_2.mp3` (pick): 3.0 s, sound at 0.39-0.99 s, peak -0.9 dB, noise floor -71.3 dB
  2. `takes/flowerpot_smash_1.mp3` (alternate): 3.0 s, sound at 0.56-1.38 s, peak -1.3 dB, noise floor -70.3 dB

#### `pizza_box_burst`

- **For:** Pizza box bursts, crumbs
- **File:** `sfx/pizza_box_burst.ogg` (1.81 s). Kind: oneshot
- **Call:** `_c_peck_crumbs()`
- **Prompt:** Cardboard box hitting the ground and bursting open, crumbs scattering
- **Takes, ranked:**
  1. `takes/pizza_box_burst_3.mp3` (pick): 3.0 s, sound at 0.66-1.34 s, peak -1.2 dB, noise floor -64.7 dB
  2. `takes/pizza_box_burst_2.mp3` (alternate): 3.0 s, sound at 0.58-0.77 s, peak -3.1 dB, noise floor -70.4 dB
  3. `takes/pizza_box_burst_1.mp3` (alternate): 3.0 s, sound at 0.58-1.96 s, peak -2.5 dB, noise floor -68.0 dB

#### `pigeons_land`

- **For:** Pigeons flutter down and coo
- **File:** `sfx/pigeons_land.ogg` (7.97 s). Kind: oneshot
- **Call:** `_c_peck_crumbs()` as the pigeons glide in
- **Note:** 8 s; fade if the shot is shorter
- **Prompt:** Several pigeons fluttering down and cooing
- **Takes, ranked:**
  1. `takes/pigeons_land_3.mp3` (pick): 8.0 s, sound at 0.04-7.89 s, peak -14.4 dB, noise floor -54.5 dB
  2. `takes/pigeons_land_2.mp3` (alternate): 10.0 s, sound at 0.03-10.00 s, peak -7.6 dB, noise floor -50.0 dB
  3. `takes/pigeons_land_1.mp3` (alternate): 12.0 s, sound at 0.08-12.00 s, peak -11.2 dB, noise floor -53.2 dB

#### `pigeons_takeoff`

- **For:** Flock takes off
- **File:** `sfx/pigeons_takeoff.ogg` (4.58 s). Kind: oneshot
- **Call:** `_c_peck_flock()`
- **Prompt:** Flock of pigeons taking off, loud wing clatter
- **Takes, ranked:**
  1. `takes/pigeons_takeoff_3.mp3` (pick): 5.0 s, sound at 0.47-2.18 s, peak -7.1 dB, noise floor -59.5 dB
  2. `takes/pigeons_takeoff_2.mp3` (alternate): 5.0 s, sound at 1.01-3.60 s, peak -8.8 dB, noise floor -63.7 dB
  3. `takes/pigeons_takeoff_1.mp3` (alternate): 6.0 s, sound at 0.17-5.41 s, peak -6.9 dB, noise floor -44.8 dB

#### `pigeon_coo`

- **For:** Single pigeon coo
- **File:** `sfx/pigeon_coo.ogg` (1.96 s), `sfx/pigeon_coo_2.ogg` (1.88 s), `sfx/pigeon_coo_3.ogg` (1.83 s). Kind: oneshot
- **Call:** `_c_peck_roof_pigeon()`, perched pigeons in the chase, lost-walnut thief (4.3)
- **Note:** Variants `_2`, `_3`
- **Prompt:** Single pigeon cooing, close
- **Takes, ranked:**
  1. `takes/pigeon_coo_2.mp3` (pick): 2.0 s, sound at 0.21-1.51 s, peak -10.0 dB, noise floor -63.6 dB
  2. `takes/pigeon_coo_1.mp3` (variant): 2.0 s, sound at 0.41-1.51 s, peak -10.4 dB, noise floor -68.6 dB
  3. `takes/pigeon_coo_3.mp3` (variant): 2.0 s, sound at 0.41-1.63 s, peak -12.8 dB, noise floor -66.4 dB

#### `pigeon_grab`

- **For:** Pigeon snatches the walnut
- **File:** `sfx/pigeon_grab.ogg` (1.84 s). Kind: oneshot
- **Call:** `_pigeons_steals()`
- **Prompt:** Pigeon snatching a small object, quick flutter and beak click
- **Takes, ranked:**
  1. `takes/pigeon_grab_2.mp3` (pick): 2.0 s, sound at 0.38-1.60 s, peak -10.1 dB, noise floor -61.6 dB
  2. `takes/pigeon_grab_3.mp3` (alternate): 2.0 s, sound at 0.17-1.18 s, peak -21.1 dB, noise floor -74.9 dB
  3. `takes/pigeon_grab_1.mp3` (alternate): 2.0 s, sound at 0.33-1.57 s, peak -21.0 dB, noise floor -70.8 dB

#### `window_glow`

- **For:** A window lights up
- **File:** `sfx/window_glow.ogg` (1.84 s). Kind: oneshot
- **Call:** `_c_bag_pizza_window()`, `_c_bag_warm_window()`, festival windows
- **Note:** G major
- **Prompt:** Warm light switching on, soft click with a gentle celesta note
- **Takes, ranked:**
  1. `takes/window_glow_3.mp3` (pick): 2.0 s, sound at 0.37-0.48 s, peak -19.4 dB, noise floor -68.4 dB, key Gmaj (0.49)
  2. `takes/window_glow_1.mp3` (alternate): 2.0 s, sound at 0.49-1.15 s, peak -25.2 dB, noise floor -137.5 dB, key C#min (0.50)
  3. `takes/window_glow_2.mp3` (alternate): 2.0 s, sound at 0.48-0.57 s, peak -17.3 dB, noise floor -69.6 dB, key Gmin (0.52)

#### `lights_on_cascade`

- **For:** Fairy lights switch on in a row
- **File:** `sfx/lights_on_cascade.ogg` (3.63 s). Kind: oneshot
- **Call:** `_c_pull_festival()`
- **Note:** G major
- **Prompt:** String of fairy lights switching on one after another, twinkling chimes
- **Takes, ranked:**
  1. `takes/lights_on_cascade_2.mp3` (pick): 4.0 s, sound at 0.39-2.82 s, peak -26.7 dB, noise floor -85.9 dB, key Gmaj (0.70)
  2. `takes/lights_on_cascade_1.mp3` (alternate): 4.0 s, sound at 0.31-2.59 s, peak -26.4 dB, noise floor -82.3 dB, key A#maj (0.45)
  3. `takes/lights_on_cascade_3.mp3` (alternate): 4.0 s, sound at 0.35-3.35 s, peak -28.5 dB, noise floor -81.5 dB, key Gmaj (0.62)

#### `power_down`

- **For:** Blackout
- **File:** `sfx/power_down.ogg` (4.76 s). Kind: oneshot
- **Call:** `_c_wake_blackout()`
- **Prompt:** Electrical power failing, deep hum dropping to silence, final click
- **Takes, ranked:**
  1. `takes/power_down_2.mp3` (pick): 6.0 s, sound at 0.48-4.82 s, peak -11.5 dB, noise floor -88.2 dB
  2. `takes/power_down_1.mp3` (alternate): 5.0 s, sound at 0.20-3.99 s, peak -17.3 dB, noise floor -80.8 dB
  3. `takes/power_down_3.mp3` (alternate): 6.0 s, sound at 0.53-4.55 s, peak -18.5 dB, noise floor -82.1 dB

#### `firework_whistle`

- **For:** Firework rocket rising
- **File:** `sfx/firework_whistle.ogg` (2.38 s). Kind: oneshot
- **Call:** `_c_pull_fireworks()`, before each burst
- **Prompt:** Single firework rocket whistling upward
- **Takes, ranked:**
  1. `takes/firework_whistle_2.mp3` (pick): 3.0 s, sound at 0.21-1.67 s, peak -1.5 dB, noise floor -70.8 dB
  2. `takes/firework_whistle_3.mp3` (alternate): 3.0 s, sound at 0.29-1.93 s, peak -9.0 dB, noise floor -77.8 dB
  3. `takes/firework_whistle_1.mp3` (alternate): 3.0 s, sound at 0.31-1.72 s, peak -14.3 dB, noise floor -72.8 dB

#### `firework_burst`

- **For:** Firework bursts
- **File:** `sfx/firework_burst.ogg` (5.69 s), `sfx/firework_burst_2.ogg` (4.58 s), `sfx/firework_burst_3.ogg` (4.38 s). Kind: oneshot
- **Call:** `_c_pull_fireworks()`; Miracle rooftop every 2-3 s
- **Note:** Variants `_2`, `_3`
- **Prompt:** Firework bursting high in the sky, boom and crackle
- **Takes, ranked:**
  1. `takes/firework_burst_2.mp3` (pick): 6.0 s, sound at 0.09-1.99 s, peak -2.3 dB, noise floor -59.3 dB
  2. `takes/firework_burst_1.mp3` (variant): 5.0 s, sound at 0.00-0.61 s, peak -4.3 dB, noise floor -63.9 dB
  3. `takes/firework_burst_3.mp3` (variant): 5.0 s, sound at 0.00-0.42 s, peak -4.4 dB, noise floor -66.6 dB

#### `smoke_rumble`

- **For:** Dark chimney smoke, ominous
- **File:** `sfx/smoke_rumble.ogg` (5.85 s). Kind: oneshot, cut at 6.0 s
- **Call:** `_c_cart_dark_smoke()`
- **Note:** Cut to 6 s with a 1.5 s fade
- **Prompt:** Low ominous wind with a dull fire crackle
- **Takes, ranked:**
  1. `takes/smoke_rumble_3.mp3` (pick): 20.0 s, sound at 0.43-18.56 s, peak -9.7 dB, noise floor -43.7 dB
  2. `takes/smoke_rumble_2.mp3` (alternate): 25.0 s, sound at 0.21-23.55 s, peak -13.4 dB, noise floor -41.6 dB
  3. `takes/smoke_rumble_1.mp3` (alternate): 25.0 s, sound at 0.43-24.72 s, peak -15.7 dB, noise floor -43.8 dB

#### `cat_stir`

- **For:** Cat wakes up
- **File:** `sfx/cat_stir.ogg` (1.96 s). Kind: oneshot
- **Call:** `_cat_event` wake stir, `_cat_arrives()`
- **Prompt:** Sleepy cat waking, short chirp-trill
- **Takes, ranked:**
  1. `takes/cat_stir_3.mp3` (pick): 2.0 s, sound at 0.12-1.95 s, peak -20.3 dB, noise floor -54.0 dB
  2. `takes/cat_stir_2.mp3` (alternate): 2.0 s, sound at 0.04-1.96 s, peak -32.9 dB, noise floor -63.7 dB
  3. `takes/cat_stir_1.mp3` (alternate): 2.0 s, sound at 0.06-2.00 s, peak -26.7 dB, noise floor -57.5 dB

#### `cat_paws`

- **For:** Cat runs
- **File:** `sfx/cat_paws.ogg` (2.89 s), `sfx/cat_paws_2.ogg` (2.90 s). Kind: oneshot
- **Call:** Cat bolt, `_cat_exit()`
- **Note:** Variant `_2`
- **Prompt:** Cat paws scampering on snowy pavement, quick
- **Takes, ranked:**
  1. `takes/cat_paws_1.mp3` (pick): 3.0 s, sound at 0.33-2.71 s, peak -16.9 dB, noise floor -57.8 dB
  2. `takes/cat_paws_3.mp3` (variant): 3.0 s, sound at 0.17-2.92 s, peak -20.5 dB, noise floor -53.2 dB
  3. `takes/cat_paws_2.mp3` (alternate): 3.0 s, sound at 0.41-3.00 s, peak -21.5 dB, noise floor -63.3 dB

#### `cans_clatter`

- **For:** Paint cans knocked over
- **File:** `sfx/cans_clatter.ogg` (2.60 s). Kind: oneshot
- **Call:** `_disturb_cat()`, with `paint_spill`
- **Prompt:** Metal paint cans knocked over and rolling, tinny clatter
- **Takes, ranked:**
  1. `takes/cans_clatter_2.mp3` (pick): 4.0 s, sound at 0.33-1.01 s, peak -2.4 dB, noise floor -65.7 dB
  2. `takes/cans_clatter_3.mp3` (alternate): 5.0 s, sound at 0.38-1.24 s, peak -0.6 dB, noise floor -67.5 dB
  3. `takes/cans_clatter_1.mp3` (alternate): 5.0 s, sound at 0.41-1.36 s, peak -1.7 dB, noise floor -66.3 dB

#### `spray_paint`

- **For:** Artist sprays the mural
- **File:** `sfx/spray_paint.ogg` (5.00 s). Kind: oneshot
- **Call:** `_c_cat_mural_start()`
- **Prompt:** Aerosol spray can hissing in short bursts
- **Takes, ranked:**
  1. `takes/spray_paint_1.mp3` (pick): 5.0 s, sound at 0.17-4.87 s, peak -27.6 dB, noise floor -59.6 dB
  2. `takes/spray_paint_2.mp3` (alternate): 6.0 s, sound at 0.11-6.00 s, peak -31.4 dB, noise floor -63.1 dB
  3. `takes/spray_paint_3.mp3` (alternate): 5.0 s, sound at 0.08-4.94 s, peak -30.0 dB, noise floor -58.7 dB

#### `mural_done`

- **For:** Mural finished
- **File:** `sfx/mural_done.ogg` (2.43 s). Kind: oneshot
- **Call:** `_c_cat_mural_done()`
- **Note:** G major
- **Prompt:** Bright glockenspiel flourish, short
- **Takes, ranked:**
  1. `takes/mural_done_3.mp3` (pick): 3.0 s, sound at 0.00-1.21 s, peak -8.4 dB, noise floor -86.1 dB, key Gmaj (0.75)
  2. `takes/mural_done_1.mp3` (alternate): 3.0 s, sound at 0.01-1.40 s, peak -7.2 dB, noise floor -84.1 dB, key Amaj (0.65)
  3. `takes/mural_done_2.mp3` (alternate): 3.0 s, sound at 0.00-1.05 s, peak -4.9 dB, noise floor -82.6 dB, key Cmaj (0.61)

#### `scarf_wind`

- **For:** Scarf blown across the road
- **File:** `sfx/scarf_wind.ogg` (4.00 s). Kind: oneshot
- **Call:** `_c_cat_scarf_zebra()`
- **Prompt:** Gust of wind carrying fabric, flutter
- **Takes, ranked:**
  1. `takes/scarf_wind_2.mp3` (pick): 4.0 s, sound at 0.28-3.67 s, peak -14.7 dB, noise floor -53.8 dB
  2. `takes/scarf_wind_1.mp3` (alternate): 5.0 s, sound at 0.19-4.77 s, peak -23.2 dB, noise floor -58.0 dB
  3. `takes/scarf_wind_3.mp3` (alternate): 4.0 s, sound at 1.49-2.02 s, peak -2.4 dB, noise floor -57.6 dB

#### `cart_wobble`

- **For:** Balloon cart wobbles
- **File:** `sfx/cart_wobble.ogg` (5.88 s). Kind: oneshot
- **Call:** `_tug_balloon()`
- **Prompt:** Wooden cart wobbling, wheel creak
- **Takes, ranked:**
  1. `takes/cart_wobble_1.mp3` (pick): 6.0 s, sound at 0.62-5.29 s, peak -15.6 dB, noise floor -54.8 dB
  2. `takes/cart_wobble_3.mp3` (alternate): 8.0 s, sound at 0.25-7.40 s, peak -21.6 dB, noise floor -58.7 dB
  3. `takes/cart_wobble_2.mp3` (alternate): 8.0 s, sound at 0.37-7.59 s, peak -20.1 dB, noise floor -56.4 dB

#### `balloon_float`

- **For:** Balloons drift away
- **File:** `sfx/balloon_float.ogg` (1.88 s). Kind: oneshot
- **Call:** `_c_pull_kids_balloons()`, `_c_meet_two_balloons()`, `_c_pull_cable_balloons()`
- **Prompt:** Soft rubbery squeak and string whisper, airy
- **Takes, ranked:**
  1. `takes/balloon_float_2.mp3` (pick): 2.0 s, sound at 0.23-1.79 s, peak -27.8 dB, noise floor -71.7 dB
  2. `takes/balloon_float_1.mp3` (alternate): 2.0 s, sound at 0.29-1.90 s, peak -31.1 dB, noise floor -74.7 dB
  3. `takes/balloon_float_3.mp3` (alternate): 5.0 s, sound at 0.21-4.80 s, peak -32.2 dB, noise floor -65.4 dB

#### `dog_paws`

- **For:** Dog runs
- **File:** `sfx/dog_paws.ogg` (3.87 s), `sfx/dog_paws_2.ogg` (4.97 s). Kind: oneshot
- **Call:** `_chase_balloon()`, `_c_pull_dog_chase()`, `_brake_for_dog()`
- **Note:** Variant `_2`
- **Prompt:** Small dog running on snow, quick paws
- **Takes, ranked:**
  1. `takes/dog_paws_1.mp3` (pick): 4.0 s, sound at 0.35-3.11 s, peak -0.9 dB, noise floor -49.1 dB
  2. `takes/dog_paws_3.mp3` (variant): 5.0 s, sound at 0.24-4.62 s, peak -8.6 dB, noise floor -48.8 dB
  3. `takes/dog_paws_2.mp3` (alternate): 5.0 s, sound at 0.88-4.38 s, peak -7.0 dB, noise floor -54.5 dB

#### `laundry_snag`

- **For:** Balloon string snags the laundry
- **File:** `sfx/laundry_snag.ogg` (1.98 s). Kind: oneshot
- **Call:** `_c_pull_laundry()`
- **Prompt:** Fabric tugged on a clothesline, line twangs
- **Takes, ranked:**
  1. `takes/laundry_snag_3.mp3` (pick): 2.0 s, sound at 0.44-1.60 s, peak -16.3 dB, noise floor -63.1 dB
  2. `takes/laundry_snag_1.mp3` (alternate): 2.0 s, sound at 0.42-1.66 s, peak -16.4 dB, noise floor -59.7 dB
  3. `takes/laundry_snag_2.mp3` (alternate): 3.0 s, sound at 0.88-2.45 s, peak -16.0 dB, noise floor -62.7 dB

#### `kids_cheer_far`

- **For:** Distant kids cheering
- **File:** `sfx/kids_cheer_far.ogg` (4.98 s). Kind: oneshot
- **Call:** `_c_pull_kids_balloons()`, snowball fight later
- **Note:** Wordless children's voices: check the no-voices rule
- **Prompt:** Distant children cheering, wordless, short
- **Takes, ranked:**
  1. `takes/kids_cheer_far_2.mp3` (pick): 5.0 s, sound at 0.07-4.63 s, peak -22.2 dB, noise floor -55.2 dB
  2. `takes/kids_cheer_far_3.mp3` (alternate): 5.0 s, sound at 0.17-4.69 s, peak -22.8 dB, noise floor -57.3 dB
  3. `takes/kids_cheer_far_1.mp3` (alternate): 6.0 s, sound at 0.19-5.66 s, peak -25.3 dB, noise floor -59.7 dB

### Premature endings and hazards

#### `feather_tear`

- **For:** Shared reset tear after any premature ending
- **File:** `sfx/feather_tear.ogg` (3.68 s). Kind: oneshot
- **Call:** `street.gd` `_crash()`: replaces the `crow_flap` used as the tear
- **Prompt:** Paper tearing in one long rip, with a puff of feathers fluttering
- **Takes, ranked:**
  1. `takes/feather_tear_3.mp3` (pick): 4.0 s, sound at 0.40-3.45 s, peak -18.9 dB, noise floor -71.8 dB
  2. `takes/feather_tear_2.mp3` (alternate): 4.0 s, sound at 0.43-3.63 s, peak -17.9 dB, noise floor -73.1 dB
  3. `takes/feather_tear_1.mp3` (alternate): 4.0 s, sound at 0.45-3.42 s, peak -22.0 dB, noise floor -72.8 dB

#### `fail_sting`

- **For:** Cartoon fail phrase under every premature ending
- **File:** `sfx/fail_sting.ogg` (3.49 s). Kind: oneshot
- **Call:** `_crash()` and the future `_lose_walnut()`, with `feather_tear`
- **Note:** G major
- **Prompt:** Short playful cartoon fail phrase: descending celesta and pizzicato notes, a soft tuba wah-wah, ending on a sleigh bell shake
- **Takes, ranked:**
  1. `takes/fail_sting_2.mp3` (pick): 4.0 s, sound at 0.00-2.38 s, peak -8.9 dB, noise floor -69.4 dB, key Gmaj (0.72)
  2. `takes/fail_sting_3.mp3` (alternate): 4.0 s, sound at 0.00-2.22 s, peak -2.4 dB, noise floor -83.3 dB, key C#maj (0.54)
  3. `takes/fail_sting_1.mp3` (alternate): 3.0 s, sound at 0.00-1.21 s, peak -4.7 dB, noise floor -65.1 dB, key Cmin (0.85)

#### `zap`

- **For:** Crow zapped by the live cable
- **File:** `sfx/zap.ogg` (2.75 s). Kind: oneshot
- **Call:** Live cable ending (ROADMAP 4.4)
- **Prompt:** Cartoon electric zap, crackle and a fizzy pop
- **Takes, ranked:**
  1. `takes/zap_3.mp3` (pick): 3.0 s, sound at 0.57-2.35 s, peak -22.5 dB, noise floor -73.5 dB
  2. `takes/zap_1.mp3` (alternate): 2.0 s, sound at 0.37-1.55 s, peak -22.9 dB, noise floor -118.7 dB
  3. `takes/zap_2.mp3` (alternate): 2.0 s, sound at 0.27-1.87 s, peak -29.5 dB, noise floor -105.1 dB

#### `lost_walnut`

- **For:** Walnut lost: sad three-note phrase
- **File:** `sfx/lost_walnut.ogg` (3.35 s). Kind: oneshot, pitch +2
- **Call:** `_lose_walnut()` (ROADMAP 1.5, 4.3) with the look-around pose
- **Note:** Pitch-shifted +2 to D minor
- **Prompt:** Three slow descending celesta notes, sad and small
- **Takes, ranked:**
  1. `takes/lost_walnut_1.mp3` (pick): 4.0 s, sound at 0.03-2.27 s, peak -3.3 dB, noise floor -76.8 dB, key Cmin (0.70)
  2. `takes/lost_walnut_3.mp3` (alternate): 4.0 s, sound at 0.00-2.48 s, peak -3.7 dB, noise floor -85.7 dB, key Cmin (0.68)
  3. `takes/lost_walnut_2.mp3` (alternate): 4.0 s, sound at 0.01-2.89 s, peak -8.9 dB, noise floor -58.1 dB, key D#min (0.73)

### Phase 2 villagers (not built yet)

#### `villager_slip`

- **For:** Villager slips on ice
- **File:** `sfx/villager_slip.ogg` (1.81 s). Kind: oneshot
- **Call:** `_c_wake_glow_trail()` (built), Startle (2.4)
- **Prompt:** Cartoon slip on ice, quick whoosh and soft bump
- **Takes, ranked:**
  1. `takes/villager_slip_1.mp3` (pick): 2.0 s, sound at 0.17-0.96 s, peak -18.5 dB, noise floor -76.6 dB
  2. `takes/villager_slip_3.mp3` (alternate): 2.0 s, sound at 0.31-0.80 s, peak -3.3 dB, noise floor -87.7 dB
  3. `takes/villager_slip_2.mp3` (alternate): 2.0 s, sound at 0.12-1.01 s, peak -20.7 dB, noise floor -86.7 dB

#### `snowball_pack`

- **For:** Boy packs a snowball
- **File:** `sfx/snowball_pack.ogg` (2.88 s). Kind: oneshot
- **Call:** Boy Drop (2.7); snowball hazard telegraph (4.8)
- **Prompt:** Hands packing a snowball, crunch
- **Takes, ranked:**
  1. `takes/snowball_pack_1.mp3` (pick): 3.0 s, sound at 0.41-2.64 s, peak -3.0 dB, noise floor -64.3 dB
  2. `takes/snowball_pack_2.mp3` (alternate): 3.0 s, sound at 0.14-2.83 s, peak -14.7 dB, noise floor -61.8 dB
  3. `takes/snowball_pack_3.mp3` (alternate): 3.0 s, sound at 0.13-2.83 s, peak -23.8 dB, noise floor -65.8 dB

#### `snowball_whoosh`

- **For:** Snowball flies past
- **File:** `sfx/snowball_whoosh.ogg` (1.29 s), `sfx/snowball_whoosh_2.ogg` (1.51 s). Kind: oneshot
- **Call:** Hazard 4.8 telegraph
- **Note:** Variant `_2`
- **Prompt:** Snowball flying past, short whoosh
- **Takes, ranked:**
  1. `takes/snowball_whoosh_3.mp3` (pick): 2.0 s, sound at 0.59-0.97 s, peak -1.7 dB, noise floor -70.3 dB
  2. `takes/snowball_whoosh_2.mp3` (variant): 2.0 s, sound at 0.41-0.93 s, peak -1.5 dB, noise floor -73.6 dB
  3. `takes/snowball_whoosh_1.mp3` (alternate): 2.0 s, sound at 0.54-1.33 s, peak -10.9 dB, noise floor -71.4 dB

#### `snowball_thud`

- **For:** Snowball hits
- **File:** `sfx/snowball_thud.ogg` (1.32 s). Kind: oneshot
- **Call:** Hazard 4.8 beat
- **Prompt:** Snowball hitting with a soft packed thud and puff
- **Takes, ranked:**
  1. `takes/snowball_thud_2.mp3` (pick): 1.5 s, sound at 0.00-0.08 s, peak -13.5 dB, noise floor -72.4 dB
  2. `takes/snowball_thud_1.mp3` (alternate): 1.5 s, sound at 0.02-0.05 s, peak -3.2 dB, noise floor -78.0 dB
  3. `takes/snowball_thud_3.mp3` (alternate): 2.0 s, sound at 0.34-0.38 s, peak -2.8 dB, noise floor -82.9 dB

#### `snow_clump_fall`

- **For:** Snow drops off a ledge
- **File:** `sfx/snow_clump_fall.ogg` (1.74 s). Kind: oneshot
- **Call:** Boy Drop (2.7)
- **Prompt:** Clump of snow falling off a ledge, soft whump
- **Takes, ranked:**
  1. `takes/snow_clump_fall_1.mp3` (pick): 2.0 s, sound at 0.36-0.84 s, peak -8.7 dB, noise floor -67.2 dB
  2. `takes/snow_clump_fall_3.mp3` (alternate): 2.0 s, sound at 0.41-0.46 s, peak -4.2 dB, noise floor -64.6 dB
  3. `takes/snow_clump_fall_2.mp3` (alternate): 3.0 s, sound at 0.95-1.74 s, peak -10.9 dB, noise floor -65.1 dB

#### `window_crack`

- **For:** Snowball cracks a window
- **File:** `sfx/window_crack.ogg` (1.06 s). Kind: oneshot
- **Call:** Boy Leave (2.7)
- **Prompt:** Snowball cracking a window, sharp crack
- **Takes, ranked:**
  1. `takes/window_crack_1.mp3` (pick): 2.0 s, sound at 0.80-1.21 s, peak -2.4 dB, noise floor -71.8 dB
  2. `takes/window_crack_3.mp3` (alternate): 1.0 s, sound at 0.01-0.32 s, peak -6.3 dB, noise floor -59.6 dB
  3. `takes/window_crack_2.mp3` (alternate): 2.0 s, sound at 0.59-1.36 s, peak -9.6 dB, noise floor -65.2 dB

#### `snow_kick`

- **For:** Kicking snow
- **File:** `sfx/snow_kick.ogg` (2.88 s). Kind: oneshot
- **Call:** Boy timeout vignette
- **Prompt:** Kicking loose snow
- **Takes, ranked:**
  1. `takes/snow_kick_2.mp3` (pick): 3.0 s, sound at 0.25-0.63 s, peak -6.7 dB, noise floor -55.9 dB
  2. `takes/snow_kick_1.mp3` (alternate): 3.0 s, sound at 0.04-2.23 s, peak -5.2 dB, noise floor -55.6 dB

#### `baguette_snatch`

- **For:** Crow snatches the baguette
- **File:** `sfx/baguette_snatch.ogg` (1.28 s). Kind: oneshot
- **Call:** Fur coat Snatch (2.1)
- **Prompt:** Crusty bread snatched, crunch with a quick whoosh
- **Takes, ranked:**
  1. `takes/baguette_snatch_3.mp3` (pick): 2.0 s, sound at 0.55-1.41 s, peak -1.5 dB, noise floor -99.5 dB
  2. `takes/baguette_snatch_1.mp3` (alternate): 2.0 s, sound at 0.48-1.37 s, peak -10.3 dB, noise floor -101.7 dB
  3. `takes/baguette_snatch_2.mp3` (alternate): 2.0 s, sound at 0.46-1.24 s, peak -8.9 dB, noise floor -80.1 dB

#### `crumbs_scatter`

- **For:** Crumb trail
- **File:** `sfx/crumbs_scatter.ogg` (1.94 s). Kind: oneshot
- **Call:** Fur coat Snatch (2.1)
- **Prompt:** Bread crumbs scattering on snow, tiny patter
- **Takes, ranked:**
  1. `takes/crumbs_scatter_3.mp3` (pick): 2.0 s, sound at 0.28-1.71 s, peak -21.1 dB, noise floor -66.9 dB
  2. `takes/crumbs_scatter_2.mp3` (alternate): 2.0 s, sound at 0.23-1.89 s, peak -32.7 dB, noise floor -80.2 dB
  3. `takes/crumbs_scatter_1.mp3` (alternate): 2.0 s, sound at 0.46-1.81 s, peak -24.8 dB, noise floor -72.2 dB

#### `baguette_munch`

- **For:** Man bites his baguette
- **File:** `sfx/baguette_munch.ogg` (1.62 s). Kind: oneshot
- **Call:** Fur coat timeout vignette
- **Prompt:** Biting crusty bread, crunchy chew
- **Takes, ranked:**
  1. `takes/baguette_munch_2.mp3` (pick): 2.0 s, sound at 0.47-1.14 s, peak -7.9 dB, noise floor -65.1 dB
  2. `takes/baguette_munch_1.mp3` (alternate): 2.0 s, sound at 0.62-1.07 s, peak -10.8 dB, noise floor -68.7 dB

#### `coffee_splash`

- **For:** Coffee flies
- **File:** `sfx/coffee_splash.ogg` (2.00 s). Kind: oneshot
- **Call:** Man in green Startle (2.4)
- **Prompt:** Hot coffee splashing from a paper cup, wet splat
- **Takes, ranked:**
  1. `takes/coffee_splash_2.mp3` (pick): 2.0 s, sound at 0.00-0.74 s, peak -6.2 dB, noise floor -61.2 dB
  2. `takes/coffee_splash_1.mp3` (alternate): 2.0 s, sound at 0.29-0.80 s, peak -11.8 dB, noise floor -73.3 dB
  3. `takes/coffee_splash_3.mp3` (alternate): 2.0 s, sound at 0.16-0.72 s, peak -11.6 dB, noise floor -68.0 dB

#### `ice_freeze`

- **For:** Spilled coffee freezes
- **File:** `sfx/ice_freeze.ogg` (3.16 s). Kind: oneshot
- **Call:** Man in green Startle (2.4)
- **Prompt:** Puddle freezing over, crisp crackle
- **Takes, ranked:**
  1. `takes/ice_freeze_2.mp3` (pick): 4.0 s, sound at 0.65-2.81 s, peak -9.8 dB, noise floor -85.0 dB
  2. `takes/ice_freeze_3.mp3` (alternate): 6.0 s, sound at 0.91-4.05 s, peak -7.5 dB, noise floor -80.5 dB
  3. `takes/ice_freeze_1.mp3` (alternate): 5.0 s, sound at 0.00-5.00 s, peak -0.7 dB, noise floor -29.6 dB

#### `cup_clink`

- **For:** Coffee handed over
- **File:** `sfx/cup_clink.ogg` (1.82 s). Kind: oneshot
- **Call:** Man in green Leave (2.4)
- **Prompt:** Paper cup handed over, soft tap
- **Takes, ranked:**
  1. `takes/cup_clink_3.mp3` (pick): 2.0 s, sound at 0.20-1.75 s, peak -18.9 dB, noise floor -72.2 dB
  2. `takes/cup_clink_1.mp3` (alternate): 2.0 s, sound at 0.42-1.75 s, peak -18.0 dB, noise floor -68.2 dB
  3. `takes/cup_clink_2.mp3` (alternate): 2.0 s, sound at 0.83-1.61 s, peak -17.3 dB, noise floor -71.5 dB

#### `coffee_sip`

- **For:** Sip of coffee
- **File:** `sfx/coffee_sip.ogg` (2.00 s). Kind: oneshot
- **Call:** Man in green timeout vignette
- **Prompt:** Small quiet sip from a cup
- **Takes, ranked:**
  1. `takes/coffee_sip_2.mp3` (pick): 2.0 s, sound at 0.16-2.00 s, peak -27.2 dB, noise floor -66.8 dB
  2. `takes/coffee_sip_1.mp3` (alternate): 2.0 s, sound at 0.34-1.87 s, peak -28.5 dB, noise floor -69.7 dB

#### `mitten_drop`

- **For:** Mitten lands in snow
- **File:** `sfx/mitten_drop.ogg` (1.34 s). Kind: oneshot
- **Call:** Girl Return (2.3), girl timeout
- **Prompt:** Wool mitten dropping onto snow, very soft flump
- **Takes, ranked:**
  1. `takes/mitten_drop_1.mp3` (pick): 1.5 s, sound at 0.48-0.62 s, peak -16.6 dB, noise floor -72.0 dB
  2. `takes/mitten_drop_3.mp3` (alternate): 1.5 s, sound at 0.54-0.71 s, peak -18.7 dB, noise floor -75.2 dB
  3. `takes/mitten_drop_2.mp3` (alternate): 5.0 s, sound at 0.57-4.27 s, peak -20.6 dB, noise floor -69.2 dB

#### `crow_drop_item`

- **For:** Crow drops a carried item
- **File:** `sfx/crow_drop_item.ogg` (1.71 s). Kind: oneshot
- **Call:** Girl Return (2.3), any carried prop
- **Prompt:** Small bird dropping an object, soft flutter
- **Takes, ranked:**
  1. `takes/crow_drop_item_3.mp3` (pick): 2.0 s, sound at 0.59-1.11 s, peak -21.2 dB, noise floor -90.2 dB
  2. `takes/crow_drop_item_1.mp3` (alternate): 3.0 s, sound at 1.02-1.42 s, peak -22.3 dB, noise floor -109.7 dB
  3. `takes/crow_drop_item_2.mp3` (alternate): 3.0 s, sound at 1.09-1.95 s, peak -23.8 dB, noise floor -96.8 dB

