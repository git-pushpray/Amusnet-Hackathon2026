# Sound picks P2

Status 2026-11-28. Picks from measurement only (librosa: key, onset, length, level, noise floor, loop seam). Nobody has listened yet. Takes are in `assets/audio/takes/<id>_<n>.mp3`. "Variants" become `<id>_2`, `<id>_3` in `sfx/` for random playback.

Processing still to do for every pick: trim leading silence (keep 5 ms), peak one-shots -3 dBFS, loops -6 dBFS, ambience -12 dBFS, ogg.

## Fix before use

| ID | Problem | Fix |
|---|---|---|
| `chase` | Neither take is in D major: take 1 C major (0.88), take 2 G major (0.83). Both 161 BPM (correct) | Use take 2: G major sits next to D. Or pitch-shift take 2 down 5 semitones to D (free, may sound slower in timbre) |
| `busker_loop` | Take 1 is D major but 108 BPM (asked 80). Take 2 is D major at 80 BPM but stops at 17.6 s | Use take 2, cut at 17.6 s to loop |
| `lost_walnut` | All three in C minor or D# minor, clash with the D score | Take 1, pitch-shift +2 semitones (C minor to D minor) |
| `amb_sewer` | Take 1 jumps 13.7 dB at the loop point | Take 2 only |
| `ice_freeze` | Take 1 is 5 s of noise (floor -30 dB) | Take 2 |
| `cable_crackle_loop` | Take 2 has its sound bunched in 4-10 s | Take 1, raise level (peak -39 dB) |
| `smoke_rumble` | All takes are 20-25 s | Take 3, use as a loop or cut to ~4 s |
| `bus_skid`, `door_close`, `rider_crash`, `crow_drop_item`, `scarf_wind` | Sound starts 1-1.8 s in | Trim (processing does this) |

## Picks

| ID | Pick | Variants | Why |
|---|---|---|---|
| amb_destiny_apocalypse | 1 | | steadiest level (2.2 dB spread), clean seam |
| amb_destiny_miracle | 1 | | take 2 spikes 8.7 dB (cheer bursts) |
| amb_evening_calm | 1 | | steadiest (0.7 dB), seam 0.7 dB |
| amb_festival | 2 | | steadier (1.4 dB vs 3.2) |
| amb_rooftop_wind | 1 | | better seam and steadier |
| amb_sewer | 2 | | take 1 seam broken |
| bike_ride_loop | 1 | | steadier |
| cable_crackle_loop | 1 | | continuous fizz |
| cat_purr_loop | 1 | | seam 0.1 dB |
| crow_wings_loop | 1 | | seam 0.1 dB |
| chase | 2 | | G major (see above) |
| busker_loop | 2 | | D major, 80 BPM, cut at 17.6 s |
| escalate_apocalypse | 1 | | B-flat major, belongs to D minor, the apocalypse key |
| escalate_miracle | 2 | | G major, fits D |
| ui_start | 2 | | G major, tighter |
| hud_shatter | 1 | | 2.3 s of shards vs 0.6 s |
| ui_timeout | 2 | | cleaner; both quiet, normalise |
| lost_walnut | 1 | | pitch-shift +2 |
| mural_done | 3 | | G major (0.75) |
| window_glow | 3 | | click then a held note, G major |
| lights_on_cascade | 2 | | 12 onsets = the cascade, G major |
| beam_reveal | 1 | | G major, louder |
| walnut_rustle | 1 | | louder |
| walnut_detach | 2 | | short sharp snap |
| walnut_land_snow | 1 | | single 0.2 s thud |
| crow_pickup | 1 | | starts at 30 ms, short |
| rider_crash | 2 | | louder, tighter clatter |
| flowerpot_smash | 2 | | earlier, shorter |
| balloon_pop | 1 | | 0.28 s, sharp |
| bus_brake_air | 2 | | lower noise than take 1 |
| cable_snap | 2 | | earlier, brighter |
| spark_burst | 1 | | crackle (13 onsets) |
| light_click | 1 | | 0.7 s vs 1.9 s |
| bus_whoosh | 1 | | smooth whoosh (8 onsets vs 21) |
| bus_skid | 2 | | smoother long squeal |
| pole_clang | 1 | | earlier, shorter |
| zap | 3 | | crackle plus pop, as asked |
| pizza_box_burst | 3 | | loudest |
| pigeons_land | 3 | | shortest (7 s) |
| pigeons_takeoff | 3 | | shortest, quick start |
| pigeon_coo | 2 | 1, 3 | repeats often |
| pigeon_grab | 2 | | loudest |
| power_down | 2 | | deepest hum (532 Hz centre) |
| firework_whistle | 2 | | loud, short |
| firework_burst | 2 | 1, 3 | big boom; 1 and 3 crackle |
| smoke_rumble | 3 | | shortest |
| cat_stir | 3 | | most detail |
| cat_paws | 1 | 3 | loudest |
| cans_clatter | 2 | | most clatter, early |
| spray_paint | 1 | | loudest |
| scarf_wind | 2 | | full 3.4 s gust |
| cart_wobble | 1 | | shortest (5.6 s) |
| balloon_float | 2 | | shorter |
| dog_paws | 1 | 3 | loudest, 3.4 s |
| laundry_snag | 3 | | shortest |
| footsteps_snow | 1 | 3 | single short step |
| door_open | 3 | | shortest |
| door_close | 2 | | tightest |
| pizza_handover | 1 | | all quiet; normalise |
| rider_getup | 3 | | |
| coin_pay | 1 | | several clinks, short |
| pedal_hard | 1 | | most chain detail |
| villager_slip | 1 | | whoosh plus bump |
| snowball_pack | 1 | | loud, 1.3 s |
| snowball_whoosh | 3 | 2 | shortest |
| snowball_thud | 2 | | thud plus puff |
| snow_clump_fall | 1 | | earliest whump |
| window_crack | 1 | | short, loud |
| kids_cheer_far | 2 | | shortest. Check the no-voices rule |
| baguette_snatch | 3 | | loudest |
| crumbs_scatter | 3 | | loudest, shortest |
| coffee_splash | 2 | | instant onset |
| ice_freeze | 2 | | take 1 broken |
| cup_clink | 3 | | earliest |
| mitten_drop | 1 | | short soft flump |
| crow_drop_item | 3 | | earliest |
| baguette_munch | 2 | | |
| coffee_sip | 2 | | |
| snow_kick | 2 | | |

Batch 1 picks (earlier): fail_sting 2, interact_ping 1 (+2), ui_tick 3, crow_land 3 (+2), feather_tear 3, amb_winter_street 1.

## Listen to first

chase 2, busker_loop 2, lost_walnut 1 (after the shift), amb_destiny_miracle 1, escalate_apocalypse 1, kids_cheer_far 2.
