# Sound Plan P2: every interaction, every outcome

Status 2026-11-28. Extends [AUDIO_PLAN.md](AUDIO_PLAN.md) (P1, built) and covers everything in ROADMAP.md. Line numbers below are from `origin/main` (5756c04).

## 0. What P1 left us

Built and kept:

- `Audio` autoload (`scenes/audio/audio.gd`): Music and SFX buses, 3 s real-time crossfades, file-name lookup in `assets/audio/sfx/`.
- Music: `main`, `ordinary`, `miracle`, `apocalypse`. All D major / D minor, 80 BPM, celesta + sleigh bells. Prompts are in the ElevenLabs flow "One Beat Early - P1 audio". Every new music cue keeps this key, tempo and palette.
- 22 SFX, 2 loops (`walnut_roll`, `bus_engine`). Settings sliders already drive the Music and SFX buses (`main_menu_settings.gd:65`).

Gaps found in the code:

| Gap | Where |
|---|---|
| 5 placeholder reuses | bell = `ui_choice_open` (dominoes 700), flowerpot smash = `glass_shatter` (615), cable short = `glass_shatter` (1164), balloon pop = `crash_boing` (1207), bus brakes = `bike_brake` (street 1293), cable snap = `glass_shatter` (street 1323) |
| `distant_apocalypse` / `distant_miracle` exist but nothing plays them on main | `destiny_fx.gd` is not on main |
| No ambience at all | the whole run is music plus one-shots |
| No UI sound outside the choice ring | menu, pause, credits, timer |
| 30 of 39 consequences are silent apart from the destiny sting | dominoes.gd |
| Built beats with no sound | helmet bonk, rider crash, landing, pickup, detach, light change, pizza delivery, sewer descent, beam, pigeon grab, rooftop landing, credits |
| Crash tear reuses `crow_flap` | street 1383 |
| P1 picks were made by measurement and nobody listened | AUDIO_PLAN.md "Known limits" |

Stale docs: AUDIO_PLAN says no volume sliders and that the ending trigger sits at the sewer beam. Both are wrong now: sliders work, and `to_ending` is in `_rooftop()` (street 1696).

## 1. Sound rules

1. **No words.** No speech, no sung lyrics. Animals are fine (cat, dog, pigeon, sparrow, mouse). People get foley only: footsteps, cloth, claps, objects. Exception for decision: distant, wordless crowd beds (cheering, kids laughing far off) for Miracle. See question at the end.
2. **Every hazard is heard at least 1 s before it can hit** (AGENTS.md, ROADMAP 10). Each hazard in section 6 has a named telegraph sound.
3. **Every outlined interaction gets a soft cue** when its outline turns on (`interact_ping`), so the player hears an option, not only sees it.
4. **Destiny is audible before the rooftop.** Two distant beds (Apocalypse, Miracle) rise with the consequence count. Escalation thresholds 10 and 18 each get a sting.
5. **One palette.** Music stays in D, 80 BPM (chase at 160 = double time). Magic sounds use celesta, glockenspiel and sleigh bells so they sit in the score.
6. **Cartoon, not injury.** Crashes are boings, splats and feather puffs. No bone, no pain.
7. **Variety on repeats.** Anything that fires more than ~3 times per run (peck, flap, bounce, footsteps, paws, drips, fireworks) ships with 2-3 variants and slight random pitch.

## 2. Engine changes (`audio.gd`, small)

All other teams call sound IDs from this document. A missing file only logs a warning, so code can land before the sound does.

| Change | How | Why |
|---|---|---|
| Variants + pitch jitter | Files named `id_2.ogg`, `id_3.ogg` are folded into one `AudioStreamRandomizer` (Godot built-in) under `id`, `random_pitch = 1.06` | No machine-gun repeats |
| Per-call volume | `Audio.sfx(id, amount := 1.0)` | Distance and intensity without extra calls |
| Loops by name | Treat every file ending in `_loop` or starting with `amb_` as a loop; drop the `LOOPS` list | Others can add loops without editing audio.gd |
| Fades for loops | `Audio.fade(id, target, seconds)` reusing the music fade code | Ambience beds, busker, destiny beds |
| Muffle | `Audio.muffle(on)`: low-pass on the Music bus (and a light one on SFX) | Sewer, pause menu, decision slow-mo |
| Time-stop feel | While the choice ring is open: music low-pass at ~900 Hz, `time_stop_in` / `time_stop_out` | The ring already slows time; now it sounds like it |
| `reset()` also stops all `amb_` and `_loop` sounds | | Clean restart after a premature ending |

About 40 lines. Self-check: `Audio` already has a headless check; add one assert that a variant set loads as a randomizer.

## 3. Music

Model `eleven_music_v2_5`, instrumental. 3 takes each, picked by ear.

| ID | Length | Prompt | Trigger |
|---|---|---|---|
| `chase` | 90 s, loops | Playful, urgent instrumental Christmas chase in D major at 160 BPM. Fast pizzicato strings, staccato celesta runs, sleigh bells on every beat, brushed snare and a bouncing tuba bass line. Mischievous and breathless, steady high energy, no big ending. | `_pigeons_steals` (street 1636): `Audio.play_music(&"chase")`; `_rooftop` crossfades to the ending as now |
| `sewer` | 90 s, loops | Dark, curious instrumental in D minor at 80 BPM. Muted celesta, plucked upright bass, soft marimba, distant water-drop percussion and a low string drone. Sneaky and small, steady energy. | Camera sinks into the sewer (`_story` 7, street 1564); mouse scene later |
| `fail_sting` | 3 s | Short playful cartoon fail phrase in D major: descending celesta and pizzicato notes, a soft tuba "wah-wah", ending on a sleigh bell shake. | Every premature ending, under the feather tear |
| `credits` (optional) | 120 s | Warm, gentle instrumental Christmas waltz in D major, celesta, felt piano, soft strings and sleigh bells, calm and grateful. | `EndCredits.play()` if the 60 s ending track runs out first. Unverified: check credits length before generating |

Stretch (Phase 4 or later): beat-synced destiny stems over `main`. Skipped for now: music v2.5 does not give exact loop lengths, so stems drift. The ambience beds in section 4 do the same job without sync.

## 4. Ambience beds (loops)

Model `eleven_text_to_sound_v3`, `loop = true`, 20-30 s, `prompt_influence` 0.4.

| ID | Prompt | Where, level |
|---|---|---|
| `amb_winter_street` | Quiet winter town ambience, soft wind, distant footsteps crunching in snow, far-off muffled traffic | From run start, 0.5. Fades to 0 in the sewer |
| `amb_rooftop_wind` | Cold wind over rooftops, soft gusts, faint chimney whistle | Pigeon chase and rooftop, 0.6 |
| `amb_sewer` | Dark sewer tunnel, slow water drips with echo, low trickle, distant pipe hum | Sewer descent and mouse scene, 0.7 |
| `amb_destiny_apocalypse` | Distant city unrest: far-off emergency sirens, low rumble, a dog barking far away | Volume = Apocalypse count / 18, max 0.6. Rooftop Apocalypse: 0.9 |
| `amb_destiny_miracle` | Distant festive town: far-off church bells, a brass band, wordless crowd cheering | Volume = Miracle count / 18, max 0.6. Rooftop Miracle: 0.9 |
| `amb_evening_calm` | Calm evening city, distant traffic hum, a few birds, soft wind | Rooftop Ordinary, 0.8 |
| `amb_festival` | Close festive street: string lights buzzing softly, crowd chatter without words, clinking cups | `pull_festival`, chase layer, 0.5 |

Also replace the procedural `distant_apocalypse.wav` / `distant_miracle.wav` with ElevenLabs takes (same IDs) and wire them in `dominoes.gd` `_count()`: one quiet play when a chain grows, 0.8 s before its consequence shows (the P1 intent).

## 5. Sound list

Format: `ID` | prompt | hook. **T** = tier (A: beat is built now; B: Phase 1-2; C: Phase 3; D: mouse). Loops end in `_loop`. Variants marked (×3). Default: 3 takes each, `prompt_influence` 0.5, default duration.

### 5.1 UI and HUD (T A)

| ID | Prompt | Hook |
|---|---|---|
| `ui_start` | Soft magical chime with a tiny sleigh bell shimmer, rising | `main_menu.gd` `play()` (148) |
| `ui_hover` | Tiny soft wooden tick, close-mic | Menu and pause buttons, focus change |
| `ui_click` | Soft wooden click with a faint bell tail | Any button press |
| `ui_back` | Soft low wooden tock | Back / Resume |
| `pause_open` | Gentle downward whoosh, muffled, like a page turning | `pause_menu.gd` `_show_pause` (55) + `Audio.muffle(true)` |
| `pause_close` | Gentle upward whoosh | `_resume` (102) + `muffle(false)` |
| `ui_slider` | Tiny soft click, very short | Settings sliders on value change, throttled |
| `ui_tick` | Single soft clock tick, close-mic (×3) | `character_frame_hud.gd` `_show_time` (141), last 3 s, on digit change |
| `ui_select` | Soft glass tap, short | `choice_ring.gd` `_select` (83) |
| `ui_timeout` | Soft fizzle, like a candle snuffed | Choice timeout (dominoes `chosen()` 127, before `destiny_ordinary`) |
| `time_stop_in` | Slow tape-stop whoosh down, soft and airy | `choice_ring.gd` `ask()` (55) with `ui_choice_open` |
| `time_stop_out` | Reverse whoosh up, quick | `confirm()` (67) and timeout |
| `interact_ping` | Very soft twinkle, single celesta note with shimmer | When any outline turns active (cat, cart, bag, villagers, props) |
| `hud_shatter` | Magical glass ring breaking into tinkling shards, soft | HUD ending takeover (`_update_takeover`) |
| `escalate_apocalypse` | Deep ominous low brass swell with a cracking rumble, 2 s | First Apocalypse threshold (10), again at 18 at +20% volume |
| `escalate_miracle` | Bright rising glockenspiel and sleigh bell swell, 2 s | First Miracle threshold (10), again at 18 |

### 5.2 Crow and walnut (T A)

| ID | Prompt | Hook |
|---|---|---|
| `crow_flap` (×3) | Use the three P1 takes as variants (no new generation) | Existing calls |
| `crow_peck` (×3) | Use the three P1 takes as variants | Existing calls |
| `crow_wings_loop` | Steady bird wingbeats, medium crow, soft air, seamless | While `airborne`, volume by speed (`_steer` 471) |
| `crow_land` (×3) | Small bird landing on snow, soft crunch | `_land()` and every `airborne = false` |
| `crow_land_roof` | Small bird landing on a tiled roof, light tap | Chase perches, `_rooftop` |
| `crow_pickup` | Beak grabbing a walnut, short hollow click | Rooftop pickup, any walnut grab |
| `crow_shake_off` | Bird ruffling its feathers, quick shake | After `stun()` (1334) |
| `walnut_rustle` | Bare tree branch rustling, light, short | `shaking_on_branch`, menu walnut shake |
| `walnut_detach` | Small dry twig snapping | `_story` 2 detach (1467-1491) |
| `walnut_helmet` | Walnut bonking a plastic bike helmet, short hollow bonk | `_story` 3 (1500) |
| `walnut_land_snow` | Walnut dropping into soft snow, muffled thud | Any walnut landing on snow |
| `walnut_spin` | Small hard object spinning fast on pavement, whirring | `_flick` (1346) |

### 5.3 Rider, bike, delivery (T A)

| ID | Prompt | Hook |
|---|---|---|
| `bike_bell` | Bicycle bell ring, two bright dings | `peck_bell` (dominoes 700, replaces placeholder), `_rider_wonders` remount (811) |
| `bike_ride_loop` | Bicycle riding on a snowy street, soft chain ticking and tyres crunching, seamless | While the rider pedals, volume by distance to camera |
| `rider_crash` | Bicycle tipping over into snow, cartoon clatter, metal rattle, soft whump | `_story` 3 crash (1500-1521) |
| `rider_getup` | Someone brushing snow off a coat, cloth rustle | Rider gets up |
| `bike_lift` | Bicycle lifted and set upright, chain rattle | Rider lifts bike |
| `pedal_hard` | Bicycle pedalled fast, chain whirring up | `peck_late_rider` (766) |
| `footsteps_snow` (×3) | Single footstep crunching in fresh snow | `_deliver_pizza` (840), `cart_seller_walks` (1147), villagers walking |
| `door_open` | Old wooden front door opening, creak, latch click | `_deliver_pizza`, doorbell 2.6 |
| `door_close` | Wooden front door closing softly, latch | `_deliver_pizza` |
| `pizza_handover` | Cardboard pizza box handed over, soft slide | `_deliver_pizza` |
| `pizza_box_burst` | Cardboard box hitting the ground and bursting open, crumbs scattering | `peck_crumbs` (717) |
| `coin_pay` | Two coins dropped into a palm, clink | `bag_buys_balloon` (812), cart timeout vignette |

### 5.4 Cat, cart, dog, villagers (T A)

| ID | Prompt | Hook |
|---|---|---|
| `cat_stir` | Sleepy cat waking, short chirp-trill | Cat wake stir (street 1412), `_cat_arrives` (932) |
| `cat_purr_loop` | Cat purring softly, close-mic, seamless | `cat_petted_scarf` (931), cat sleep timeout, `cat_on_chimney` (quiet) |
| `cat_paws` (×3) | Cat paws scampering on snowy pavement, quick | Cat bolt, `_cat_exit` |
| `cat_land` | Cat landing on a roof, soft thump | Cat roof leaps |
| `cans_clatter` | Metal paint cans knocked over and rolling, tinny clatter | `_disturb_cat` (1437) with `paint_spill` |
| `flowerpot_smash` | Terracotta flower pot smashing on pavement, cartoon crunch | `_c_wake_flowerpot` (615, replaces placeholder) |
| `cart_wobble` | Wooden cart wobbling, wheel creak | `_tug_balloon` (1065) |
| `cart_roll_loop` | Wooden cart wheels rolling on cobbles, seamless | `pull_cart_rolls` (1078) |
| `balloon_pop` | Rubber balloon popping, sharp, cartoon | `meet_balloon_pops` (1207, replaces placeholder), cable short |
| `balloon_float` | Soft rubbery squeak and string whisper, airy | Balloons drifting off (`pull_kids_balloons`, `meet_two_balloons`, `pull_cable_balloons`) |
| `dog_paws` (×3) | Small dog running on snow, quick paws | `_chase_balloon` (1102), `pull_dog_chase` (1000), `_brake_for_dog` |
| `dog_whimper` | Small dog whimpering softly, short | `wake_dog_hides` (877) |
| `dog_bark_far` | Dog bark far down the street, distant, echoing | `wake_barking` (842): replaces the volume-ramp placeholder with far, mid, near |
| `laundry_snag` | Fabric tugged on a clothesline, line twangs | `pull_laundry` (1011) |
| `cloth_drop` | Shirt or scarf dropping onto snow, soft flump | `meet_balloon_pops`, `cat_petted_scarf`, scarf catch |
| `kids_cheer_far` | Distant children cheering, wordless, short | `pull_kids_balloons` (1036), snowball fight |
| `clap_small` | Two people clapping briefly, outdoors | `pull_busker` (1058) |
| `busker_loop` | Music model, 30 s: Solo acoustic guitar Christmas busking tune in D major at 80 BPM, fingerpicked, warm and cheerful, loops cleanly | `pull_busker`; volume by distance; stops on Steal (2.5) |
| `villager_slip` | Cartoon slip on ice, quick whoosh and soft bump | `wake_glow_trail` (853), Startle (2.4) |
| `glow_shimmer` | Magical shimmer, celesta sparkle with a soft hum | `wake_glow_trail`, `wake_paw_roofs`, `wake_glowing_cat`, `meet_glow_art` |
| `spray_paint` | Aerosol spray can hissing in short bursts | `cat_mural_start` (950) |
| `mural_done` | Bright glockenspiel flourish, short | `cat_mural_done` (985) |
| `scarf_wind` | Gust of wind carrying fabric, flutter | `cat_scarf_zebra` (973) |

### 5.5 Crossroad and bus (T A)

| ID | Prompt | Hook |
|---|---|---|
| `light_click` | Traffic light relay click with a short beep | `_lamp()` (1122), each light change |
| `bus_brake_air` | City bus air brakes hissing and squealing to a stop | `_brake_for_dog` (1293, replaces `bike_brake`), `pull_bus_stops`, girl Leave (2.3) |
| `bus_skid` | Heavy bus tyres skidding on ice, long squeal | `wake_bus_skid` (890), `meet_ice_spin` |
| `bus_whoosh` | Large vehicle passing close, rush of air | `_flick` (1346) and every bus pass |
| `pole_clang` | Heavy vehicle clipping a metal pole, deep clang | `_snap_power_line` (1321) |
| `cable_snap` | Thick power cable snapping, whip crack with electric pop | `_snap_power_line` (1323, replaces `glass_shatter`) |
| `cable_crackle_loop` | Live electric cable fizzing and crackling, seamless | After the snap, hazard 4.4 telegraph |
| `spark_burst` | Electric sparks bursting, short zap and crackle | `_sparks()` (377), `cart_cable_short` (1164), junction box |

### 5.6 Destiny consequences (T A)

| ID | Prompt | Hook |
|---|---|---|
| `pigeons_land` | Several pigeons fluttering down and cooing | `peck_crumbs` (717) |
| `pigeons_takeoff` | Flock of pigeons taking off, loud wing clatter | `peck_flock` (779) |
| `pigeon_coo` (×3) | Single pigeon cooing, close | `peck_roof_pigeon` (794), perched pigeons in the chase |
| `pigeon_grab` | Pigeon snatching a small object, quick flutter and beak click | `_pigeons_steals` (1636) |
| `window_glow` | Warm light switching on, soft click with a gentle celesta note | `bag_pizza_window` (805), `bag_warm_window` (828), `pull_festival` windows |
| `lights_on_cascade` | String of fairy lights switching on one after another, twinkling chimes | `pull_festival` (1093) |
| `lamp_fizz` | Street lamp fizzing, buzzing and flickering | `_flicker()` (451), Peck box (2.8) |
| `power_down` | Electrical power failing, deep hum dropping to silence, final click | `wake_blackout` (898), `meet_blackout` |
| `firework_whistle` | Single firework rocket whistling upward | `pull_fireworks` (1130) |
| `firework_burst` (×3) | Firework bursting high in the sky, boom and crackle | `pull_fireworks`, rooftop Miracle |
| `smoke_rumble` | Low ominous wind with a dull fire crackle | `cart_dark_smoke` (1180) |

### 5.7 Premature endings and hazards (T A for built, B for new)

| ID | Prompt | Hook |
|---|---|---|
| `feather_tear` | Paper tearing in one long rip, with a puff of feathers fluttering | Shared reset, every premature ending (replaces `crow_flap` at street 1383) |
| `camera_splat` | Cartoon splat against glass with a rubbery squeak | `_crash()` (1366), with `crash_boing` |
| `obstacle_bonk` | Bird bonking into a metal lamp post, cartoon bong | 4.2 obstacle collision, fast hit |
| `zap` | Cartoon electric zap, crackle and a fizzy pop | 4.4 live cable |
| `anomaly_hum_loop` | Low pulsing otherworldly hum, wobbling, seamless | 4.5 telegraph |
| `anomaly_warp` | Reverse whoosh into a warped wobble, sci-fi | 4.5 ending beat |
| `bunting_tangle` | Fabric bunting rustling, small bells jingling in a tangle | 4.6 |
| `cat_growl` | Cat growling low, then a short hiss | 4.7 telegraph |
| `cat_swipe` | Quick paw swipe, cartoon whoosh | 4.7 beat |
| `snowball_whoosh` | Snowball flying past, short whoosh | 4.8 telegraph, Drop/Leave (2.7) |
| `snowball_thud` | Snowball hitting with a soft packed thud and puff | 4.8 beat |
| `lost_walnut` | Music-style sting: three slow descending celesta notes, sad and small | 4.3 lost walnut, with the look-around |

Each premature ending = telegraph (≥1 s before) → own beat → `fail_sting` + `feather_tear`.

### 5.8 New interactions (ROADMAP section 2, T B and C)

| Item | IDs and prompts |
|---|---|
| 2.1 Fur coat Snatch (B) | `baguette_snatch`: Crusty bread snatched, crunch with a quick whoosh. `crumbs_scatter`: Bread crumbs scattering on snow, tiny patter. `baguette_munch`: Biting crusty bread, crunchy chew (timeout). Decoys reuse `pigeon_coo`, `pigeons_land` |
| 2.2 Bird feeder Peck (C) | `seed_spray`: Bird seed spraying across snow, dry rattling scatter. `sparrow_chirp` (×3): Single sparrow chirp. `sparrows_song_loop`: Several sparrows singing on a roof, seamless (ending). `feeder_refill`: Seed poured into a wooden feeder |
| 2.3 Girl Return (B) | `mitten_drop`: Wool mitten dropping onto snow, very soft flump. `crow_drop_item`: Small bird dropping an object, soft flutter. Leave reuses `bus_brake_air`. No crying sound (rule 1); use `lost_walnut`-style sad pluck if needed |
| 2.4 Man in green Startle (B) | `coffee_splash`: Hot coffee splashing from a paper cup, wet splat. `ice_freeze`: Puddle freezing over, crisp crackle. `cup_clink`: Paper cup handed over, soft tap (Leave). `coffee_sip`: Small sip from a cup, quiet (timeout) |
| 2.5 Busker Steal (C) | `coin_snatch`: Single coin snatched from a guitar case, bright clink. `busker_stop`: Guitar strings muted suddenly, short scrape. `coin_flip`: Coin flipped in the air, ring and catch. `coins_count`: Coins clinking in a hand (timeout). Stop `busker_loop` on Steal |
| 2.6 Doorbell Ring (C) | `doorbell`: Brass doorbell ring, old house. Reuse `door_open`. `cookie_crunch`: Biting a crisp cookie |
| 2.7 Boy Drop (B) | `snow_clump_fall`: Clump of snow falling off a ledge, soft whump. `snowball_pack`: Hands packing a snowball, crunch. Reuse `snowball_whoosh`, `snowball_thud`, `kids_cheer_far`. `window_crack`: Snowball cracking a window, sharp crack. `snow_kick`: Kicking loose snow (timeout) |
| 2.8 Junction box Peck (C) | `metal_peck`: Beak tapping a metal box, tinny. Reuse `spark_burst`, `lamp_fizz`. `light_jam_loop`: Traffic light buzzing and clicking erratically, seamless. `guard_whistle`: Crossing guard whistle, two short blasts (Leave) |
| 2.9 Sewer valve Turn (D) | `valve_creak`: Rusty valve wheel turning, metal creak. `pipes_groan`: Old pipes groaning under pressure. `steam_hiss_loop`: Steam hissing from a manhole, seamless. `pipe_burst`: Pipe bursting, water gushing. `flood_loop`: Water flooding across a street, seamless |
| 2.10 Roof snow Knock (C) | `snow_knock`: Snow knocked off a roof edge, soft thump. `roof_snow_slide`: Snow sliding off a roof, heavy whoosh and thud. `car_alarm_loop`: Car alarm wailing, seamless. `sled_whoosh`: Sled sliding fast on snow |

### 5.9 Crossovers (ROADMAP section 3)

| Id | Sound |
|---|---|
| `meet_swarm` | `pigeon_swarm_loop`: Huge flock of pigeons circling, constant wingbeats, seamless |
| `meet_dozens` | Reuse `pigeon_swarm_loop` at 0.5 + `pigeon_coo` |
| `meet_anomaly` | `coffee_sizzle`: Hot liquid hitting a glowing surface, sizzle. Then `anomaly_hum_loop` |
| `meet_scarf_back` | Reuse `cloth_drop` + `glow_shimmer` |
| `meet_warm_busker` | `busker_loop` fades in early |
| `meet_ice_spin` | Reuse `bus_skid` (long) + `bus_horn` |
| `meet_blackout` | Reuse `power_down` at full + `spark_burst` |
| `meet_steam_dance` | `busker_loop` + `steam_hiss_loop` + `amb_festival` |
| `meet_scarf_snowman` | Reuse `glow_shimmer` |
| `meet_snow_fort` | Reuse `roof_snow_slide` + `kids_cheer_far` |

### 5.10 Mouse sequence (T D)

| ID | Prompt |
|---|---|
| `transition_swirl` | Soft magical swirl whoosh, sleigh bell tail (crow to mouse and back, same sound both ways: it does not hint at destiny) |
| `mouse_steps` (×3) | Tiny mouse feet pattering on wet stone |
| `mouse_squeak` (×3) | Small mouse squeak, short |
| `mouse_jump` | Tiny quick hop, soft air |
| `mouse_land` | Tiny landing on wet stone, soft tap |
| `mouse_catch` | Mouse catching a walnut, hollow thunk |
| `mouse_push` | Small object pushed across stone, scrape |
| `flush_rumble` | Distant rushing water building in a tunnel, rumble (4.9 telegraph, 2 s before) |
| `gate_slam` | Metal sewer gate slamming shut, echo |
| `washed_away` | Water rushing and sweeping, cartoon gush |
| `walnut_updraft` | Air rushing up a pipe, rising whoosh |
| `drain_pop` | Walnut popping out of a street drain, plonk |

### 5.11 Timeout vignettes (ROADMAP section 7)

All play `ui_timeout`, then the vignette sound, then `destiny_ordinary` (already wired).

| Choice | Sound |
|---|---|
| Bag | `bike_bell` |
| Cat | `cat_purr_loop` 2 s |
| Balloon cart | `coin_pay` + `balloon_float` |
| Fur coat | `baguette_munch` |
| Bird feeder | `sparrow_chirp` |
| Girl | `cloth_drop` |
| Man in green | `coffee_sip` |
| Busker | `coins_count` |
| Doorbell | `door_open` |
| Boy | `snow_kick` |
| Junction box | `light_click` |
| Sewer valve | `amb_sewer` drip only |
| Roof snow | `roof_snow_slide` at 0.4 |

### 5.12 Rooftop endings

Rooftop is shared (AGENTS.md). Only the panorama sound changes:

| Ending | Sound |
|---|---|
| Apocalypse | `apocalypse` music + `amb_destiny_apocalypse` 0.9 + `car_alarm_loop` if Knock, `flood_loop` if valve Leave |
| Miracle | `miracle` music + `amb_destiny_miracle` 0.9 + `firework_burst` every 2-3 s + `sparrows_song_loop` if feeder Leave + `busker_loop` far if busker played |
| Ordinary | `ordinary` music + `amb_evening_calm` |

Crow on the roof: `crow_land_roof`, `crow_pickup`, then the look-around in silence under the music.

## 6. Hazard telegraphs (must be heard ≥1 s before the hit)

| Hazard | Telegraph | Lead |
|---|---|---|
| 4.1 Bus | `bus_horn` + `bus_engine` swell (built) | built |
| 4.2 Obstacle | none needed (solid art), `obstacle_bonk` on hit | - |
| 4.3 Lost walnut | `pigeon_coo` from the thief only, louder as it pulls away | continuous |
| 4.4 Live cable | `cable_crackle_loop`, volume by distance | from the snap |
| 4.5 Anomaly | `anomaly_hum_loop` | from spawn |
| 4.6 Bunting | `bunting_tangle` bells jingle quietly when within 300 px | ~1.5 s |
| 4.7 Cat ambush | `cat_growl` | 1 s |
| 4.8 Snowball | `snowball_pack` then `snowball_whoosh` | 1.2 s |
| 4.9 Flush gate | `flush_rumble` | 2 s |

## 6b. Reuse, do not generate

Checked 2026-11-28 against `assets/audio/` on every branch, `prototype01/assets/audio/` and the ElevenLabs flows "One Beat Early - P1 audio" and "Follow the Walnut - game audio" (the earlier prototype of this game).

| Plan ID | Use instead | Source |
|---|---|---|
| `ui_click`, `ui_hover`, `ui_back`, `ui_slider` | `ui_choice_pick` ("soft wooden click") | P1 |
| `time_stop_in` | `ui_choice_open` (it is already a tape-stop slowdown) | P1 |
| `time_stop_out` | `ui_choice_open` reversed in processing | P1 |
| `walnut_helmet` | `bonk.mp3` ("walnut bonking off a plastic bicycle helmet") | prototype01 |
| `bike_bell` | `bell.mp3` ("bicycle bell, two quick dings") | prototype01 |
| `distant_apocalypse` | `siren.mp3` ("distant emergency sirens, low ominous rumble"), low-passed | prototype01 |
| `distant_miracle` | `cheer.mp3` ("street crowd cheering"), low-passed | prototype01 |
| `camera_splat` | `crash_boing` + `shatter.mp3` ("glass screen shatter") | P1 + prototype01 |
| `obstacle_bonk` | spare `crash_boing` takes 1, 2, 4 | P1 takes |
| `dog_bark_far` | `dog_bark` low-passed | P1 |
| `glow_shimmer` | spare `destiny_miracle` takes 2, 3 | P1 takes |
| `walnut_detach` | branch creak + twig snap, generation `m67ofoFOfYYjZIqgOi5Y` in flow "One Small Landing", if it can be downloaded | other flow |
| `pause_open` (optional) | `whoosh.mp3` ("soft camera swoop transition") | prototype01 |
| Mouse: `mouse_squeak`, `gate_slam`, `valve_creak`, `washed_away`, `mouse_jump`, splash | `squeak`, `gate`, `valve`, `water`, `jump`, `splash` .mp3 | prototype01 |

Not reused: prototype01 `music_sewer.mp3`. It was made without the instrumental flag (it may have vocals) and is not in D / 80 BPM. None of the prototype01 files have been listened to; check each by ear before use.

## 7. Generation protocol

1. New ElevenLabs flow **"One Beat Early - P2 audio"**, one group per section (UI, Crow, Rider, Cat-cart, Crossroad, Consequences, Endings, Interactions, Mouse, Ambience, Music).
2. One node per ID, labelled with the ID. One clear sound per node (model guide: layered prompts blur).
3. 3 takes per node (music too). Loops: `loop = true`, 20-30 s. One-shots: leave duration unset unless the table says so.
4. Order: Tier A first (it is wired and demoed now), then ambience and music, then B, C, D. Generate everything; wire only when the feature exists.
5. Count: about 140 new IDs × 3 takes ≈ 420 SFX generations, plus 12-15 music generations. On any failed generation, stop and report the exact error. No retries without OK.

## 8. Picking and processing

1. **Pre-filter by measurement** (librosa, installed): reject takes with >50 ms leading silence, clipping, or a loop seam jump >3 dB.
2. **Pick by ear.** One person listens to the 2-3 survivors per ID in the flow and picks. This fixes the main P1 risk.
3. New script `tools/process_audio.py`: trim leading silence (keep 5 ms), peak one-shots to -3 dBFS, loops to -6 dBFS, ambience to -12 dBFS, write `.ogg` into `assets/audio/sfx/`. Variants keep `_2`, `_3`. All takes go to `assets/audio/takes/` (already `.gdignore`d). Music stays mp3 in `assets/audio/music/`.

## 9. Wiring order

| Step | Work | Who |
|---|---|---|
| 1 | `audio.gd` changes (section 2). Merge to main first so every team can call IDs | audio |
| 2 | Tier A one-liners in `street.gd`, `dominoes.gd`, UI scripts. Single lines only, merged quickly to avoid conflicts with the animation and backend work in the same files | audio |
| 3 | Ambience beds + destiny bed volumes in `dominoes.gd` `_count()` + escalation stings | audio |
| 4 | Chase and sewer music, time-stop muffle, pause muffle | audio |
| 5 | Phase 1-4 features: whoever builds a feature adds its `Audio.sfx(&"id")` lines from this document | each feature owner |
| 6 | Mix pass by ear on four routes: all Peck/Wake/Pull, all Leave, all timeouts, one premature ending each | audio |
| 7 | Update AUDIO_PLAN.md and GAME_DESIGN.md, delete stale lines | audio |

Demo priority (5-minute pitch): steps 1-4 and the Tier A list make the butterfly effect audible in one run: a peck → bell → crumbs → pigeons → the swarm in the chase, with the destiny bed rising underneath.

## 10. Open decision

Rule 1 allows distant, wordless crowd and kids sounds (`amb_destiny_miracle`, `amb_festival`, `kids_cheer_far`). If the team wants zero human vocal sounds, swap those three for bells, brass and fireworks only.
