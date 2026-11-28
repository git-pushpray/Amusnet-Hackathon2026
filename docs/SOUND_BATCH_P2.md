# Sound batch P2: final generation list

Status 2026-11-28. The list we generate this month. Prompts and hooks come from [SOUND_PLAN.md](SOUND_PLAN.md); reused sounds are in its section 6b and are not on this list.

## Budget

ElevenLabs balance on 2026-11-28: 61,949 credits left (Creator, resets about 2026-12-14).

Rates assumed (unverified, set high on purpose): sound effect take ~120 credits, loop ~40 credits per second, music ~2,600 credits per minute.

| Part | Items | Credits (est.) |
|---|---|---|
| Music | 2 | ~6,900 |
| Loops | 11 | ~13,200 |
| One-shots, 3 takes | 69 | ~24,800 |
| One-shots, 2 takes | 3 | ~700 |
| **Total** | **85** | **~45,700** |
| Spare | | ~16,200 (26%) |

Checkpoint: after batch 1, read the account usage (free) and divide by the takes made. If the real cost per take is above the assumption, cut from the bottom of batch 5 first, then batch 4.

## Settings

| Kind | Model | Settings |
|---|---|---|
| One-shot | `eleven_text_to_sound_v3` | 3 takes, duration unset, `prompt_influence` 0.5 |
| Loop | `eleven_text_to_sound_v3` | 2 takes, `loop` true, `duration_seconds` 15, `prompt_influence` 0.4 |
| Music | `eleven_music_v2_5` | 2 takes, `instrumental` true, `lyrics_type` instrumental |

New flow: "One Beat Early - P2 audio", one node per ID, node label = ID. On any failed generation: stop and report the exact error, no retry.

## Batch 1: calibration (~3,000)

Cheap, used on every run. Check credits after this batch.

| ID | Kind | Prompt |
|---|---|---|
| `feather_tear` | one-shot | Paper tearing in one long rip, with a puff of feathers fluttering |
| `fail_sting` | one-shot | Short playful cartoon fail phrase: descending celesta and pizzicato notes, a soft tuba wah-wah, ending on a sleigh bell shake |
| `interact_ping` | one-shot | Very soft twinkle, single celesta note with shimmer |
| `ui_tick` | one-shot | Single soft clock tick, close-mic |
| `crow_land` | one-shot | Small bird landing on snow, soft crunch |
| `amb_winter_street` | loop | Quiet winter town ambience, soft wind, distant footsteps crunching in snow, far-off muffled traffic |

## Batch 2: wow and destiny (~11,800)

The parts the jury hears: the chase, destiny drifting, the time stop, the endings.

| ID | Kind | Prompt |
|---|---|---|
| `chase` | music, 60 s | Playful, urgent instrumental Christmas chase in D major at 160 BPM. Fast pizzicato strings, staccato celesta runs, sleigh bells on every beat, brushed snare and a bouncing tuba bass line. Mischievous and breathless, steady high energy, no big ending. |
| `amb_destiny_apocalypse` | loop | Distant city unrest: far-off emergency sirens, low rumble, a dog barking far away |
| `amb_destiny_miracle` | loop | Distant festive town: far-off church bells, a brass band, wordless crowd cheering |
| `amb_rooftop_wind` | loop | Cold wind over rooftops, soft gusts, faint chimney whistle |
| `amb_evening_calm` | loop | Calm evening city, distant traffic hum, a few birds, soft wind |
| `escalate_apocalypse` | one-shot | Deep ominous low brass swell with a cracking rumble |
| `escalate_miracle` | one-shot | Bright rising glockenspiel and sleigh bell swell |
| `hud_shatter` | one-shot | Magical glass ring breaking into tinkling shards, soft |
| `ui_start` | one-shot | Soft magical chime with a tiny sleigh bell shimmer, rising |
| `ui_timeout` | one-shot | Soft fizzle, like a candle snuffed |

## Batch 3: built beats that are silent or use stand-ins (~10,900)

Every run hits these.

| ID | Kind | Prompt |
|---|---|---|
| `crow_wings_loop` | loop | Steady bird wingbeats, medium crow, soft air, seamless |
| `bike_ride_loop` | loop | Bicycle riding on a snowy street, soft chain ticking and tyres crunching |
| `cable_crackle_loop` | loop | Live electric cable fizzing and crackling |
| `amb_sewer` | loop | Dark sewer tunnel, slow water drips with echo, low trickle, distant pipe hum |
| `walnut_rustle` | one-shot | Bare tree branch rustling, light, short |
| `walnut_detach` | one-shot | Small dry twig snapping. Skip if the "One Small Landing" take can be downloaded |
| `walnut_land_snow` | one-shot | Walnut dropping into soft snow, muffled thud |
| `crow_pickup` | one-shot | Beak grabbing a walnut, short hollow click |
| `rider_crash` | one-shot | Bicycle tipping over into snow, cartoon clatter, metal rattle, soft whump |
| `flowerpot_smash` | one-shot | Terracotta flower pot smashing on pavement, cartoon crunch |
| `balloon_pop` | one-shot | Rubber balloon popping, sharp, cartoon |
| `bus_brake_air` | one-shot | City bus air brakes hissing and squealing to a stop |
| `cable_snap` | one-shot | Thick power cable snapping, whip crack with electric pop |
| `spark_burst` | one-shot | Electric sparks bursting, short zap and crackle |
| `light_click` | one-shot | Traffic light relay click with a short beep |
| `bus_whoosh` | one-shot | Large vehicle passing close, rush of air |
| `bus_skid` | one-shot | Heavy bus tyres skidding on ice, long squeal |
| `pole_clang` | one-shot | Heavy vehicle clipping a metal pole, deep clang |
| `beam_reveal` | one-shot | Soft airy shimmer swell |
| `zap` | one-shot | Cartoon electric zap, crackle and a fizzy pop |
| `lost_walnut` | one-shot | Three slow descending celesta notes, sad and small |

## Batch 4: consequence chains, the butterfly effect (~11,700)

| ID | Kind | Prompt |
|---|---|---|
| `busker_loop` | music, 20 s | Solo acoustic guitar Christmas busking tune in D major at 80 BPM, fingerpicked, warm and cheerful, loops cleanly |
| `amb_festival` | loop | Festive street: string lights buzzing softly, crowd chatter without words, clinking cups |
| `cat_purr_loop` | loop | Cat purring softly, close-mic |
| `pizza_box_burst` | one-shot | Cardboard box hitting the ground and bursting open, crumbs scattering |
| `pigeons_land` | one-shot | Several pigeons fluttering down and cooing |
| `pigeons_takeoff` | one-shot | Flock of pigeons taking off, loud wing clatter |
| `pigeon_coo` | one-shot | Single pigeon cooing, close |
| `pigeon_grab` | one-shot | Pigeon snatching a small object, quick flutter and beak click |
| `window_glow` | one-shot | Warm light switching on, soft click with a gentle celesta note |
| `lights_on_cascade` | one-shot | String of fairy lights switching on one after another, twinkling chimes |
| `power_down` | one-shot | Electrical power failing, deep hum dropping to silence, final click |
| `firework_whistle` | one-shot | Single firework rocket whistling upward |
| `firework_burst` | one-shot | Firework bursting high in the sky, boom and crackle |
| `smoke_rumble` | one-shot | Low ominous wind with a dull fire crackle |
| `cat_stir` | one-shot | Sleepy cat waking, short chirp-trill |
| `cat_paws` | one-shot | Cat paws scampering on snowy pavement, quick |
| `cans_clatter` | one-shot | Metal paint cans knocked over and rolling, tinny clatter |
| `spray_paint` | one-shot | Aerosol spray can hissing in short bursts |
| `mural_done` | one-shot | Bright glockenspiel flourish, short |
| `scarf_wind` | one-shot | Gust of wind carrying fabric, flutter |
| `cart_wobble` | one-shot | Wooden cart wobbling, wheel creak |
| `balloon_float` | one-shot | Soft rubbery squeak and string whisper, airy |
| `dog_paws` | one-shot | Small dog running on snow, quick paws |
| `laundry_snag` | one-shot | Fabric tugged on a clothesline, line twangs |

## Batch 5: delivery and Phase 2 villagers (~8,300)

The delivery beat is built and silent. The villager sounds are for the Phase 2 interactions being built now (fur coat, girl, man in green, boy). Cut from the bottom of this batch first if credits run short.

| ID | Kind | Prompt |
|---|---|---|
| `footsteps_snow` | one-shot | Single footstep crunching in fresh snow |
| `door_open` | one-shot | Old wooden front door opening, creak, latch click |
| `door_close` | one-shot | Wooden front door closing softly, latch |
| `pizza_handover` | one-shot | Cardboard pizza box handed over, soft slide |
| `rider_getup` | one-shot | Someone brushing snow off a coat, cloth rustle |
| `coin_pay` | one-shot | Two coins dropped into a palm, clink |
| `pedal_hard` | one-shot | Bicycle pedalled fast, chain whirring up |
| `villager_slip` | one-shot | Cartoon slip on ice, quick whoosh and soft bump |
| `snowball_pack` | one-shot | Hands packing a snowball, crunch |
| `snowball_whoosh` | one-shot | Snowball flying past, short whoosh |
| `snowball_thud` | one-shot | Snowball hitting with a soft packed thud and puff |
| `snow_clump_fall` | one-shot | Clump of snow falling off a ledge, soft whump |
| `window_crack` | one-shot | Snowball cracking a window, sharp crack |
| `kids_cheer_far` | one-shot | Distant children cheering, wordless, short |
| `baguette_snatch` | one-shot | Crusty bread snatched, crunch with a quick whoosh |
| `crumbs_scatter` | one-shot | Bread crumbs scattering on snow, tiny patter |
| `coffee_splash` | one-shot | Hot coffee splashing from a paper cup, wet splat |
| `ice_freeze` | one-shot | Puddle freezing over, crisp crackle |
| `cup_clink` | one-shot | Paper cup handed over, soft tap |
| `mitten_drop` | one-shot | Wool mitten dropping onto snow, very soft flump |
| `crow_drop_item` | one-shot | Small bird dropping an object, soft flutter |
| `baguette_munch` | one-shot, 2 takes | Biting crusty bread, crunchy chew |
| `coffee_sip` | one-shot, 2 takes | Small quiet sip from a cup |
| `snow_kick` | one-shot, 2 takes | Kicking loose snow |

## Left for after the reset

Sewer music (the main theme muffled covers it for now), the credits track, the Phase 3 props (feeder, busker coin, doorbell, junction box, roof snow), crossover-only loops (`pigeon_swarm_loop`, `anomaly_hum_loop`, `car_alarm_loop`, `steam_hiss_loop`, `flood_loop`), hazards 4.5-4.7, and the mouse sequence.
