# Audio Inventory

Updated 2026-11-29 on branch `audio/fire-chain-elevenlabs`. The P2 pack (84 sounds, branch
`audio/p2-sound-pack`) is not merged into `main` and is not listed here.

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
| Brake | bike_brake.ogg | ElevenLabs | 3 | street.gd _peck_bag(), fire_chain.gd fire engine parks |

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

### Fire chain and fireworks (replaced the PixelLab WAVs on 2026-11-29)
| Sound | File | Source | Take Used | Trigger |
|-------|------|--------|-----------|---------|
| Fire crackle (loop) | fire_crackle.ogg | ElevenLabs | fire_crackle_3 | fire_chain.gd while the house burns |
| Fire engine siren | fire_siren.ogg | ElevenLabs | fire_siren_2 | fire_chain.gd _rescue() |
| Hose spray (loop) | hose_spray.ogg | ElevenLabs | hose_spray_1 | fire_chain.gd while the hose is on |
| Crowd panic (wordless screams) | crowd_panic.ogg | ElevenLabs | crowd_panic_3 | fire_chain.gd start_panic(): everyone runs at once |
| Single person scream | person_scream.ogg | ElevenLabs | scream_woman_3 | fire_chain.gd _walk_up_and_flee(): each latecomer |
| Hydrant valve clank | valve_clank.ogg | ElevenLabs | valve_clank_3 | fire_chain.gd crow steals / drops the wheel |
| Cable zap | cable_zap.ogg | ElevenLabs | zap_3 (P2 take) | fire_chain.gd cable sparks and falls |
| Firework pop | firework_pop.ogg | ElevenLabs | firework_burst_2 (P2 take) | dominoes.gd finale, end_credits.gd shells |

Details, measurements and levels: `docs/SOUND_FIRE_CHAIN.md`.

### Generated Distant Effects (assets/audio/sfx/)
| Sound | File | Source | Generator | Use |
|-------|------|--------|-----------|-----|
| Distant apocalypse | distant_apocalypse.wav | Generated | tools/gen_distant_sfx.py | not played on main |
| Distant miracle | distant_miracle.wav | Generated | tools/gen_distant_sfx.py | not played on main |

## Takes (assets/audio/takes/, not imported: .gdignore)

- Music: 16 tracked takes (`music_<track>_<n>.mp3`).
- SFX: 3 takes per ID for the sounds above (crash_boing has 4), plus the 27 fire chain takes
  (`fire_crackle`, `fire_siren`, `hose_spray`, `crowd_panic`, `valve_clank`, `person_scream`, `scream_man`, `scream_woman`, `scream_horror`, `_1` to `_3`).
- The reused `zap_3.mp3` and `firework_burst_2.mp3` come from the P2 batch.

## Processing

- Original SFX one-shots: leading silence trimmed (5 ms kept), peak -3 dBFS. Loops: untouched, peak -6 dBFS.
- Fire chain set: `py -3 tools/process_audio.py tools/audio_picks_fire.json`. Level matched to the old
  PixelLab files (capped at -14 dB), peaks limited to -1 dBFS, loops crossfaded 0.1 s at the wrap.
- Music: copied unchanged from ElevenLabs. Level adjusted by audio.gd: Miracle +2 dB, Apocalypse +1.6 dB.

## To Swap a Sound

1. Pick a take from `assets/audio/takes/` (same `<id>`).
2. Add or change its row in a picks JSON (`tools/audio_picks_fire.json` shows the options).
3. Run `py -3 tools/process_audio.py <picks.json>` from the repo root. It writes `sfx/<id>.ogg`.
4. Delete any `.wav` with the same name. `audio.gd` loads by file name, so two files would clash.
5. Open the project in Godot (or run `--headless --import`) so the new file is imported.
