# Audio Inventory

## Music (assets/audio/music/)

| Track | File | Source | Take Used | Notes |
|-------|------|--------|-----------|-------|
| Main menu & gameplay | main.mp3 | ElevenLabs | 4 | D major, 80 BPM, loops from 12 s |
| Ending: Ordinary | ordinary.mp3 | ElevenLabs | 1 | D major, steady |
| Ending: Miracle | miracle.mp3 | ElevenLabs | 3 | D major, 0.97 confidence match |
| Ending: Apocalypse | apocalypse.mp3 | ElevenLabs | 4 | D major, starts 1.4 s silence (skipped) |

## Sound Effects (assets/audio/sfx/)

### UI
| Sound | File | Source | Take Used | Trigger |
|-------|------|--------|-----------|---------|
| Choice ring open | ui_choice_open.ogg | ElevenLabs | 3 | choice_ring.gd ask() |
| Choice picked | ui_choice_pick.ogg | ElevenLabs | 2 | choice_ring.gd confirm() |

### Destiny
| Sound | File | Source | Take Used | Trigger |
|-------|------|--------|-----------|---------|
| Apocalypse stinger | destiny_apocalypse.ogg | ElevenLabs | 1 | character_frame_hud.gd push_destiny() |
| Ordinary stinger | destiny_ordinary.ogg | ElevenLabs | 2 | character_frame_hud.gd push_destiny() |
| Miracle stinger | destiny_miracle.ogg | ElevenLabs | 1 | character_frame_hud.gd push_destiny() |

### Crow
| Sound | File | Source | Take Used | Trigger |
|-------|------|--------|-----------|---------|
| Flap wings | crow_flap.ogg | ElevenLabs | 3 | street.gd _steer() on take-off |
| Peck | crow_peck.ogg | ElevenLabs | 1 | street.gd _bird() peck animations |
| Caw | crow_caw.ogg | ElevenLabs | 1 | street.gd _bird() surprised reaction |

### Walnut
| Sound | File | Source | Take Used | Trigger |
|-------|------|--------|-----------|---------|
| Bounce | walnut_bounce.ogg | ElevenLabs | 1 | street.gd _nut() bounce animation |
| Grate/scrape | walnut_grate.ogg | ElevenLabs | 1 | street.gd _nut() grate animation |
| Roll (loop) | walnut_roll.ogg | ElevenLabs | 2 | street.gd _nut() while rolling |

### Bike/Rider
| Sound | File | Source | Take Used | Trigger |
|-------|------|--------|-----------|---------|
| Brake | bike_brake.ogg | ElevenLabs | 3 | street.gd _peck_bag() |

### Cat
| Sound | File | Source | Take Used | Trigger |
|-------|------|--------|-----------|---------|
| Meow | cat_meow.ogg | ElevenLabs | 1 | street.gd _disturb_cat() |

### Paint
| Sound | File | Source | Take Used | Trigger |
|-------|------|--------|-----------|---------|
| Paint spill | paint_spill.ogg | ElevenLabs | 1 | street.gd _disturb_cat() |

### Balloon & Dog
| Sound | File | Source | Take Used | Trigger |
|-------|------|--------|-----------|---------|
| Balloon squeak | balloon_squeak.ogg | ElevenLabs | 1 | street.gd _tug_balloon() |
| Dog bark | dog_bark.ogg | ElevenLabs | 1 | street.gd _tug_balloon() |

### Bus
| Sound | File | Source | Take Used | Trigger |
|-------|------|--------|-----------|---------|
| Bus horn | bus_horn.ogg | ElevenLabs | 2 | street.gd _bus_pass() |
| Bus engine (loop) | bus_engine.ogg | ElevenLabs | 1 | street.gd _bus_pass() |

### Impact/Crash
| Sound | File | Source | Take Used | Trigger |
|-------|------|--------|-----------|---------|
| Cartoon boing crash | crash_boing.ogg | ElevenLabs | 3 | street.gd _crash() |
| Glass shatter | glass_shatter.ogg | ElevenLabs | 1 | street.gd _crash() |

### Generated Distant Effects (assets/audio/sfx/)
| Sound | File | Source | Generator | Use |
|-------|------|--------|-----------|-----|
| Distant apocalypse | distant_apocalypse.wav | Generated | tools/gen_distant_sfx.py | destiny_fx.gd quiet background |
| Distant miracle | distant_miracle.wav | Generated | tools/gen_distant_sfx.py | destiny_fx.gd quiet background |

## Unused Takes (assets/audio/takes/)

### Music takes (77 total, not imported due to .gdignore)
- music_main_1.mp3, music_main_2.mp3, music_main_3.mp3
- music_ordinary_1.mp3, music_ordinary_2.mp3, music_ordinary_3.mp3, music_ordinary_4.mp3
- music_miracle_1.mp3, music_miracle_2.mp3, music_miracle_3.mp3, music_miracle_4.mp3
- music_apocalypse_1.mp3, music_apocalypse_2.mp3, music_apocalypse_3.mp3, music_apocalypse_4.mp3

### SFX takes (all ElevenLabs generates, 3 variants per ID)
- balloon_squeak_1.mp3, balloon_squeak_2.mp3, balloon_squeak_3.mp3
- bike_brake_1.mp3, bike_brake_2.mp3, bike_brake_3.mp3
- bus_engine_1.mp3, bus_engine_2.mp3, bus_engine_3.mp3
- bus_horn_1.mp3, bus_horn_2.mp3, bus_horn_3.mp3
- cat_meow_1.mp3, cat_meow_2.mp3, cat_meow_3.mp3
- crash_boing_1.mp3, crash_boing_2.mp3, crash_boing_3.mp3, crash_boing_4.mp3
- crow_caw_1.mp3, crow_caw_2.mp3, crow_caw_3.mp3
- crow_flap_1.mp3, crow_flap_2.mp3, crow_flap_3.mp3
- crow_peck_1.mp3, crow_peck_2.mp3, crow_peck_3.mp3
- destiny_apocalypse_1.mp3, destiny_apocalypse_2.mp3, destiny_apocalypse_3.mp3
- destiny_miracle_1.mp3, destiny_miracle_2.mp3, destiny_miracle_3.mp3
- destiny_ordinary_1.mp3, destiny_ordinary_2.mp3, destiny_ordinary_3.mp3
- dog_bark_1.mp3, dog_bark_2.mp3, dog_bark_3.mp3
- glass_shatter_1.mp3, glass_shatter_2.mp3, glass_shatter_3.mp3
- paint_spill_1.mp3, paint_spill_2.mp3, paint_spill_3.mp3
- ui_choice_open_1.mp3, ui_choice_open_2.mp3, ui_choice_open_3.mp3
- ui_choice_pick_1.mp3, ui_choice_pick_2.mp3, ui_choice_pick_3.mp3
- walnut_bounce_1.mp3, walnut_bounce_2.mp3, walnut_bounce_3.mp3
- walnut_grate_1.mp3, walnut_grate_2.mp3, walnut_grate_3.mp3
- walnut_roll_1.mp3, walnut_roll_2.mp3, walnut_roll_3.mp3

## Processing

**All SFX (assets/audio/sfx/):**
- One-shots: leading silence trimmed (5 ms kept), peak -3 dBFS
- Loops: untouched in time, peak -6 dBFS
- Format: .ogg (except generated .wav distant effects)

**Music (assets/audio/music/):**
- Copied unchanged from ElevenLabs
- Level adjusted by audio.gd: Miracle +2 dB, Apocalypse +1.6 dB, Main +0.0 dB, Ordinary +0.0 dB

## To Swap a Sound

1. Pick a take from `assets/audio/takes/` (same `<id>`)
2. Convert to `.ogg` if SFX (use ffmpeg: `ffmpeg -i take.mp3 -c:a libvorbis -q:a 7 out.ogg`)
3. Copy over the file in `sfx/` or `music/` with the same name
4. Code loads by filename automatically

## P2 Audio (not generated yet)

Planned for future generation (PixelLab or ElevenLabs):
- ui_start, ui_tick, crow_land, walnut_helmet, walnut_rustle
- bike_bell, light_click, bus_whoosh, sewer_drip, beam_reveal
- amb_winter_street, amb_sirens, amb_celebration, amb_evening

See `docs/AUDIO_PLAN.md` section "Still to generate (P2)" for prompts.
