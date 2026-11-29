# Fire chain sounds: ElevenLabs replacements for the PixelLab clips

Date: 2026-11-29. Branch: `audio/fire-chain-elevenlabs`, cut from `main` at `f9fc432`.

## Why

The Apocalypse fire chain (house fire, firefighters, hydrant choice, panic) and the Miracle fireworks
came in with commits `6fb6690` and `ca1307c`. Their sounds were made with the PixelLab library, not
ElevenLabs like the rest of the game. They are short 44.1 kHz stereo WAVs that sound off next to the
ElevenLabs set:

| ID | File on main | Length |
|---|---|---|
| `fire_crackle` | `assets/audio/sfx/fire_crackle.wav` | 6.04 s (loop) |
| `fire_siren` | `assets/audio/sfx/fire_siren.wav` | 2.97 s |
| `hose_spray` | `assets/audio/sfx/hose_spray.wav` | 2.97 s (loop) |
| `crowd_panic` | `assets/audio/sfx/crowd_panic.wav` | 2.51 s |
| `valve_clank` | `assets/audio/sfx/valve_clank.wav` | 1.02 s |
| `cable_zap` | `assets/audio/sfx/cable_zap.wav` | 1.49 s |
| `firework_pop` | `assets/audio/sfx/firework_pop.wav` | 2.51 s |

This branch adds 15 new ElevenLabs takes for the first five, and picks existing ElevenLabs takes for
the last two. **It does not change the game yet:** the PixelLab WAVs are still what plays. See
"Swapping them in" below.

## Where each sound plays

| ID | Trigger | Code |
|---|---|---|
| `fire_crackle` | Loop while the house burns. Volume follows the heat and the camera's distance to the house | `scenes/map/fire_chain.gd:500`, `:608`, `:614` |
| `fire_siren` | Once, as the fire engine comes up the street (`_rescue()`) | `scenes/map/fire_chain.gd:647` |
| `hose_spray` | Loop while the firefighters hose the house, at volume 0.6. Stops when the valve is stolen or the fire is out | `scenes/map/fire_chain.gd:615`, `:678`, `:875` |
| `crowd_panic` | The water stops: everyone near the house runs (`start_panic()`), then once per latecomer who walks up and flees | `scenes/map/fire_chain.gd:966`, `:988` |
| `valve_clank` | The crow twists the wheel off the hydrant, and when it leaves the wheel on a roof | `scenes/map/fire_chain.gd:864`, `:906` |
| `cable_zap` | The garland cable sparks, snaps and lands live | `scenes/map/fire_chain.gd:303`, `:418`, `:447` |
| `firework_pop` | Miracle finale shells and the end-credits show | `scenes/map/dominoes.gd:1470`, `scenes/ui/end_credits.gd:309` |

`scenes/audio/audio.gd` loads every `.ogg` and `.wav` in `assets/audio/sfx/` by file name, and loops
the IDs listed in `LOOPS` (`walnut_roll`, `bus_engine`, `fire_crackle`, `hose_spray`). It loops both
WAV and OGG files, so no code change is needed for the swap.

## Generation

- Tool: ElevenLabs MCP (creative flows), one flow, one node per sound.
- Flow: `Ej3jzx7cDlLAuI1E3w53` (ElevenLabs workspace, "Flows").
- Model: `eleven_text_to_sound_v3`, `prompt_influence` 0.3 (default), 3 takes per sound.
- Estimate before the run: 792 credits. **Actual charge: 240 credits** (27 + 17 + 20 + 13 + 3 per take).
- All 15 generations completed with no failures. All 15 files are distinct (different MD5).

| ID | Loop | Duration | Prompt |
|---|---|---|---|
| `fire_crackle` | yes | 8 s | House fire burning steadily, crackling timber and low roar, occasional pops, close-mic |
| `fire_siren` | no | 5 s | Fire engine siren approaching down a city street, two-tone wail growing louder |
| `hose_spray` | yes | 6 s | Fire hose blasting a strong water jet onto a brick wall, steady hiss and splatter |
| `crowd_panic` | no | 4 s | Small crowd fleeing in fear, wordless frightened gasps and muffled screams, mid-distance, no words |
| `valve_clank` | no | 1 s | Heavy iron hydrant valve wheel twisted off, metallic clank and grinding scrape |

The `crowd_panic` prompt follows the brief for the screams: wordless, frightening enough for the
Apocalypse, but not sharp. "Muffled" and "mid-distance" keep it off the top end.

The takes are saved as `assets/audio/takes/<id>_<n>.mp3` (n = 1..3), next to the other takes.
Godot does not import that folder (`.gdignore`).

## Analysis

The takes were measured with librosa (mono mix). Nobody has listened to them yet. Columns:

- **peak / rms**: dBFS of the raw take. `tools/process_audio.py` normalises the peak later, so loudness
  alone does not decide a pick.
- **crest**: peak minus RMS in dB. High = spiky (pops, transients), low = even.
- **lead**: silence before the sound starts (-40 dBFS threshold). The one-shot processing trims it.
- **centroid**: median spectral centroid. Higher = brighter or harsher.
- **HF**: share of energy above 4 kHz. This is the "sharpness" check for the screams and the hose.
- **env**: RMS of the first third minus the last third, in dB. Positive = gets quieter, negative = builds up.
- **steady**: spread of the RMS (dB) over the sounding part. Low = steady bed, good for loops.
- **seam / jump** (loops only): RMS of the last 50 ms minus the first 50 ms, and the sample step where
  the loop wraps. Near 0 = a clean loop with no bump or click.

### fire_crackle (loop)

| Take | peak | rms | crest | centroid | HF | steady | seam | jump |
|---|---|---|---|---|---|---|---|---|
| 1 | -21.1 | -41.6 | 20.5 | 1984 Hz | 1.5 % | 2.1 | +2.1 dB | 0.000 |
| 2 | -10.2 | -43.7 | 33.5 | 2139 Hz | 20.8 % | 2.9 | -5.8 dB | 0.001 |
| **3** | -8.3 | -41.9 | 33.6 | 1915 Hz | 11.2 % | 2.5 | -1.7 dB | 0.001 |

**Pick: take 3.** It has real pops on top of the roar (high crest), stays steady, and has a small loop
seam. Take 2 has the same pops but a 5.8 dB dip at the wrap, so the loop would pulse every 8 s. Take 1
is the cleanest loop but dull (1.5 % HF, few pops). Keep take 1 as the fallback if 3 crackles too much
under the music.

### fire_siren (one-shot)

| Take | peak | rms | lead | centroid | env |
|---|---|---|---|---|---|
| 1 | -28.6 | -43.1 | 579 ms | 1483 Hz | -2.0 dB |
| **2** | -21.8 | -37.4 | 0 ms | 1311 Hz | -6.3 dB |
| 3 | -25.1 | -40.7 | 386 ms | 1592 Hz | -1.0 dB |

**Pick: take 2.** It is the only take that clearly builds up (-6.3 dB, i.e. 6.3 dB louder at the end).
That matches "approaching" and the engine arriving on screen. It also starts at once, which suits a
one-shot fired by code. Takes 1 and 3 are nearly flat.

### hose_spray (loop)

| Take | peak | rms | crest | centroid | HF | steady | seam | jump |
|---|---|---|---|---|---|---|---|---|
| **1** | -5.5 | -20.4 | 14.9 | 4145 Hz | 11.3 % | 0.8 | +0.4 dB | 0.041 |
| 2 | -6.0 | -22.5 | 16.5 | 4635 Hz | 21.9 % | 2.3 | 0.0 dB | 0.011 |
| 3 | -5.6 | -18.9 | 13.3 | 5027 Hz | 25.4 % | 0.7 | +0.3 dB | 0.079 |

**Pick: take 1.** It is steady (0.8 dB), the least harsh of the three (11.3 % HF), and its wrap jump is
half of take 3's. Take 3 is as steady but the brightest, and its 0.079 sample jump at the wrap can click.
Take 2 has the cleanest wrap but surges (2.3 dB spread), which reads as the jet wavering. Note: take 1
still has a small step at the wrap, so listen for a click on the loop (see Risks).

### crowd_panic (one-shot)

| Take | peak | rms | lead | centroid | HF | env |
|---|---|---|---|---|---|---|
| **1** | -12.1 | -28.2 | 0 ms | 2159 Hz | 0.4 % | +12.6 dB |
| 2 | -14.6 | -31.3 | 189 ms | 2008 Hz | 0.4 % | +3.0 dB |
| 3 | -14.8 | -32.7 | 308 ms | 2029 Hz | 0.7 % | +2.6 dB |

All three meet the "not too sharp" brief: under 1 % of their energy is above 4 kHz.

**Pick: take 1.** It hits at once and is loud at the start, then fades by 12.6 dB as the crowd runs
away. That fits the code: `start_panic()` plays it the moment the water stops and everyone bolts. It
also plays again for each latecomer, and a front-loaded clip that fades does not pile up into a wall of
noise. Takes 2 and 3 are flatter and would suit a background bed instead.

**Must check by ear:** the prompt asked for no words, but a measurement cannot prove there are none.

### valve_clank (one-shot)

| Take | peak | rms | lead | centroid | env |
|---|---|---|---|---|---|
| 1 | -27.2 | -45.8 | 289 ms | 3126 Hz | -12.2 dB |
| 2 | -18.4 | -36.9 | 234 ms | 2473 Hz | -2.2 dB |
| **3** | -23.4 | -41.5 | 53 ms | 2744 Hz | +21.2 dB |

**Pick: take 3.** It has a hard clank at the front that decays by 21 dB, so the hit lands on the frame
the crow wrenches the wheel off. Take 1 is backwards (it gets louder towards the end, so the hit comes
late). Take 2 is even all the way, more scrape than clank. Take 3 is quiet raw, but processing
normalises it to -3 dBFS peak.

### Reused takes (no new credits)

These ElevenLabs takes are already on the unmerged `audio/p2-sound-pack` branch (`9e0b832`), picked in
its `docs/SOUND_PICKS_P2.md`. They are not committed on this branch: get them from that branch's
`assets/audio/takes/`.

| Replaces | Take | Why |
|---|---|---|
| `cable_zap` | `zap_3.mp3` | Earlier pick: "crackle plus pop, as asked". Alternative: `spark_burst_1.mp3` (13 crackle onsets) |
| `firework_pop` | `firework_burst_2.mp3` | Earlier pick: "big boom". `firework_burst_1` and `_3` crackle, for variety later |

## Picks summary

| ID | Take | Process as |
|---|---|---|
| `fire_crackle` | `fire_crackle_3.mp3` | loop |
| `fire_siren` | `fire_siren_2.mp3` | oneshot |
| `hose_spray` | `hose_spray_1.mp3` | loop |
| `crowd_panic` | `crowd_panic_1.mp3` | oneshot |
| `valve_clank` | `valve_clank_3.mp3` | oneshot |
| `cable_zap` | `zap_3.mp3` | oneshot |
| `firework_pop` | `firework_burst_2.mp3` | oneshot |

## Swapping them in (not done on this branch)

1. Listen to the picks. Change a pick if it sounds wrong. The measurements are a guide, not a verdict.
2. Copy `tools/process_audio.py` from the `audio/p2-sound-pack` branch (needs librosa, numpy,
   soundfile). Give it a picks JSON with the seven rows above. Run it from the repo root. It writes
   `assets/audio/sfx/<id>.ogg`. Oneshots get silence trimmed and peak -3 dBFS. Loops are left whole at
   peak -6 dBFS.
3. Delete the seven PixelLab `.wav` files (and their `.import` files) in `assets/audio/sfx/`. Otherwise
   `audio.gd` would load two files with the same key.
4. Open the project in Godot so it imports the new `.ogg` files, then play the Apocalypse route with the
   hydrant stolen and with it left, and the Miracle ending.
5. Update `AUDIO_INVENTORY.md`.

## Risks and open checks

- **Not listened to.** All picks come from measurements only.
- **Words in `crowd_panic`.** Check by ear that no take contains speech.
- **Loop clicks.** `hose_spray_1` has a small sample step at the wrap (0.041). If it clicks in game,
  add a few-millisecond crossfade at the wrap, or switch to take 2.
- **Loudness.** Not checked against the music in game. `fire_chain.gd` already sets crackle and hose
  volumes, so tune those numbers if needed.
- **Siren length.** The new siren is 5 s against 2.97 s before. It is one-shot and the engine parks
  in that time, so it should fit. Check it does not run over the brake sound at `fire_chain.gd:651`.
- **Old inventory.** `AUDIO_INVENTORY.md` (in Downloads) lists none of these seven sounds. It also
  calls the music takes "77 total" but lists only 15.
- **P2 pack not merged.** `audio/p2-sound-pack` (84 sounds) is still not on `main`. This branch does
  not touch it.
