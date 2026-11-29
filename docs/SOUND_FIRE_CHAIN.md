# Fire chain sounds: ElevenLabs replacements for the PixelLab clips

Date: 2026-11-29. Branch: `audio/fire-chain-elevenlabs`, cut from `main` at `f9fc432`.

## Summary

The Apocalypse fire chain (house fire, firefighters, hydrant choice, panic) and the Miracle fireworks
came in with commits `6fb6690` and `ca1307c`. Their seven sounds were made with the PixelLab library,
not ElevenLabs like the rest of the game. This branch replaces all seven with ElevenLabs sounds:

- five new sounds, generated as 3 takes each (15 takes, 240 credits);
- two takes reused from the earlier P2 batch (no new credits);
- the best take of each, picked by measurement and a speech check (66 credits);
- processed to `.ogg` at the old files' loudness, with seamless loops;
- the PixelLab `.wav` files removed;
- checked headless in Godot 4.7.2 (import, the Audio autoload, 4 Apocalypse autopilot runs).

Total ElevenLabs spend: **306 credits**. No game code changed.

Added afterwards: an individual scream, `person_scream`, for each latecomer who walks up to the fire
and runs (see the last section). That is one new sound and one changed line of code.

## Where each sound plays

| ID | Trigger | Code |
|---|---|---|
| `fire_crackle` | Loop while the house burns. Volume follows the heat and the camera's distance to the house | `scenes/map/fire_chain.gd:500`, `:608`, `:614` |
| `fire_siren` | Once, as the fire engine comes up the street (`_rescue()`) | `scenes/map/fire_chain.gd:647` |
| `hose_spray` | Loop while the firefighters hose the house, at volume 0.6. Stops when the valve is stolen or the fire is out | `scenes/map/fire_chain.gd:615`, `:678`, `:875` |
| `crowd_panic` | The water stops: everyone near the house runs at once (`start_panic()`) | `scenes/map/fire_chain.gd:965` |
| `person_scream` | Every 2.2 to 3.6 s one more villager walks up, sees the fire and runs (`_walk_up_and_flee()`). This used to replay `crowd_panic` | `scenes/map/fire_chain.gd:988` |
| `valve_clank` | The crow twists the wheel off the hydrant, and when it leaves the wheel on a roof | `scenes/map/fire_chain.gd:864`, `:906` |
| `cable_zap` | The garland cable sparks, snaps and lands live | `scenes/map/fire_chain.gd:303`, `:418`, `:447` |
| `firework_pop` | Miracle finale shells, and the big end-credits shells (plus 35 % of the others) | `scenes/map/dominoes.gd:1470`, `scenes/ui/end_credits.gd:309` |

`scenes/audio/audio.gd` loads every `.ogg` and `.wav` in `assets/audio/sfx/` by file name. It loops the
IDs in `LOOPS` (`walnut_roll`, `bus_engine`, `fire_crackle`, `hose_spray`), for OGG as well as WAV, so
the swap needs no code change. `Audio.volume()` sets a player's volume in linear amounts, and
`fire_chain.gd` drives the crackle (0.1 to 1.0) and the hose (0.6) with it.

## Generation

- Tool: ElevenLabs MCP (creative flows). One flow, `Ej3jzx7cDlLAuI1E3w53`, with one node per sound.
- Model: `eleven_text_to_sound_v3`, `prompt_influence` 0.3 (default), 3 takes per sound.
- Estimate before the run: 792 credits. **Actual charge: 240 credits** (per take: crackle 27, siren 17,
  hose 20, panic 13, clank 3).
- All 15 completed, none failed, all 15 files distinct (different MD5).

| ID | Loop | Duration | Prompt |
|---|---|---|---|
| `fire_crackle` | yes | 8 s | House fire burning steadily, crackling timber and low roar, occasional pops, close-mic |
| `fire_siren` | no | 5 s | Fire engine siren approaching down a city street, two-tone wail growing louder |
| `hose_spray` | yes | 6 s | Fire hose blasting a strong water jet onto a brick wall, steady hiss and splatter |
| `crowd_panic` | no | 4 s | Small crowd fleeing in fear, wordless frightened gasps and muffled screams, mid-distance, no words |
| `valve_clank` | no | 1 s | Heavy iron hydrant valve wheel twisted off, metallic clank and grinding scrape |

The `crowd_panic` prompt follows the brief: wordless, frightening enough for the Apocalypse, but not
sharp. "Muffled" and "mid-distance" keep it off the top end. Wordless screams also respect the design
rule of no dialogue in gameplay (`AGENTS.md`).

All takes are in `assets/audio/takes/<id>_<n>.mp3` (n = 1..3). Godot does not import that folder.

## Analysis of the takes

The takes were measured with librosa (mono mix). Columns:

- **peak / rms**: dBFS of the raw take.
- **crest**: peak minus RMS in dB. High = spiky (pops, transients), low = even.
- **lead**: silence before the sound starts (-40 dBFS threshold). One-shot processing trims it.
- **centroid**: median spectral centroid. Higher = brighter or harsher.
- **HF**: share of energy above 4 kHz. The "sharpness" check for the screams and the hose.
- **env**: RMS of the first third minus the last third, in dB. Positive = gets quieter, negative = builds up.
- **steady**: spread of the RMS (dB) over the sounding part. Low = steady bed, good for loops.
- **seam / jump** (loops): RMS of the last 50 ms minus the first 50 ms, and the sample step where the
  loop wraps. Near 0 = a clean loop with no bump or click.

### fire_crackle (loop)

| Take | peak | rms | crest | centroid | HF | steady | seam | jump |
|---|---|---|---|---|---|---|---|---|
| 1 | -21.1 | -41.6 | 20.5 | 1984 Hz | 1.5 % | 2.1 | +2.1 dB | 0.000 |
| 2 | -10.2 | -43.7 | 33.5 | 2139 Hz | 20.8 % | 2.9 | -5.8 dB | 0.001 |
| **3** | -8.3 | -41.9 | 33.6 | 1915 Hz | 11.2 % | 2.5 | -1.7 dB | 0.001 |

**Pick: take 3.** Real pops on top of the roar (high crest), steady, a small seam. Take 2 has the same
pops but dips 5.8 dB at the wrap, so the loop would pulse every 8 s. Take 1 is the cleanest loop but
dull (1.5 % HF, few pops). Take 1 is the fallback if 3 crackles too much under the music.

### fire_siren (one-shot)

| Take | peak | rms | lead | centroid | env |
|---|---|---|---|---|---|
| 1 | -28.6 | -43.1 | 579 ms | 1483 Hz | -2.0 dB |
| **2** | -21.8 | -37.4 | 0 ms | 1311 Hz | -6.3 dB |
| 3 | -25.1 | -40.7 | 386 ms | 1592 Hz | -1.0 dB |

**Pick: take 2.** The only take that clearly builds up (6.3 dB louder at the end), matching "approaching"
and the engine arriving on screen. It starts at once. Takes 1 and 3 are nearly flat.

### hose_spray (loop)

| Take | peak | rms | crest | centroid | HF | steady | seam | jump |
|---|---|---|---|---|---|---|---|---|
| **1** | -5.5 | -20.4 | 14.9 | 4145 Hz | 11.3 % | 0.8 | +0.4 dB | 0.041 |
| 2 | -6.0 | -22.5 | 16.5 | 4635 Hz | 21.9 % | 2.3 | 0.0 dB | 0.011 |
| 3 | -5.6 | -18.9 | 13.3 | 5027 Hz | 25.4 % | 0.7 | +0.3 dB | 0.079 |

**Pick: take 1.** Steady (0.8 dB) and the least harsh (11.3 % HF). Take 3 is as steady but the
brightest, with the biggest wrap step. Take 2 surges (2.3 dB), which reads as the jet wavering. The
wrap step of take 1 is removed by the crossfade (see Processing).

### crowd_panic (one-shot)

| Take | peak | rms | lead | centroid | HF | env | words (Scribe) |
|---|---|---|---|---|---|---|---|
| **1** | -12.1 | -28.2 | 0 ms | 2159 Hz | 0.4 % | +12.6 dB | none |
| 2 | -14.6 | -31.3 | 189 ms | 2008 Hz | 0.4 % | +3.0 dB | none |
| 3 | -14.8 | -32.7 | 308 ms | 2029 Hz | 0.7 % | +2.6 dB | none |

All three meet "not too sharp": under 1 % of their energy is above 4 kHz.

**Speech check:** each take was run through ElevenLabs Scribe (`eleven_scribe_v1`, 22 credits each).
All three came back with an **empty transcript** and a language confidence of 0.12, so no words were
recognised.

**Pick: take 1.** It hits at once and is loud at the start, then fades by 12.6 dB as the crowd runs
off. That fits the code: `start_panic()` plays it the moment the water stops and everyone bolts. It
also plays again for each latecomer, and a clip that fades does not pile up into a wall of noise.
Takes 2 and 3 are flatter, closer to a background bed.

### valve_clank (one-shot)

| Take | peak | rms | lead | centroid | env |
|---|---|---|---|---|---|
| 1 | -27.2 | -45.8 | 289 ms | 3126 Hz | -12.2 dB |
| 2 | -18.4 | -36.9 | 234 ms | 2473 Hz | -2.2 dB |
| **3** | -23.4 | -41.5 | 53 ms | 2744 Hz | +21.2 dB |

**Pick: take 3.** A hard clank at the front that decays by 21 dB, so the hit lands when the crow wrenches
the wheel off. Take 1 is backwards (the hit comes late). Take 2 is even all the way, more scrape than clank.

### Reused takes (no new credits)

From the `audio/p2-sound-pack` branch (`9e0b832`), picked in its `docs/SOUND_PICKS_P2.md`. Both takes
are committed on this branch too (same files), so the processing runs from here.

| Replaces | Take | Why |
|---|---|---|
| `cable_zap` | `zap_3.mp3` | Earlier pick: "crackle plus pop, as asked". Alternative: `spark_burst_1.mp3` |
| `firework_pop` | `firework_burst_2.mp3` | Earlier pick: "big boom". `firework_burst_1` and `_3` crackle |

## Processing

`tools/process_audio.py` is copied from the `audio/p2-sound-pack` branch and extended with three
options. `tools/audio_picks_fire.json` holds the picks. Run from the repo root:

    py -3 tools/process_audio.py tools/audio_picks_fire.json

New options:

- `src`: the take's ID when it differs from the output ID (`zap` -> `cable_zap`, `firework_burst` -> `firework_pop`).
- `xfade` (loops): the last 0.1 s is crossfaded (equal power) into the start, so the wrap is seamless.
- `act_db`: normalise the level of the sounding part (RMS of frames within 30 dB of the loudest)
  instead of the peak, then a 5 ms look-ahead limiter holds peaks at -1 dBFS.

**Why `act_db`:** normalising by peak, the old pipeline's way, would have left the new crackle about
30 dB quieter than the PixelLab one. Its pops set the peak, and its crest factor is 33.6 dB against
9.7 dB for the old WAV. The volumes in `fire_chain.gd` were tuned by ear against the old files. So
each new sound is set to the old file's level, capped at -14 dB:

| ID | Old WAV level | Target | Result | Peak | Length | Notes |
|---|---|---|---|---|---|---|
| `fire_crackle` | -9.9 | -14.0 | -14.8 | -0.6 | 7.90 s | loop, xfade 0.1 s |
| `hose_spray` | -14.1 | -14.1 | -14.3 | -0.8 | 5.90 s | loop, xfade 0.1 s |
| `fire_siren` | -11.3 | -14.0 | -14.3 | -0.6 | 5.00 s | |
| `crowd_panic` | -11.8 | -14.0 | -16.0 | -0.4 | 3.94 s | limiter takes 2 dB off the loudest screams |
| `valve_clank` | -22.6 | -22.6 | -22.6 | -4.9 | 1.00 s | |
| `cable_zap` | -18.7 | -18.7 | -18.8 | -0.9 | 2.75 s | |
| `firework_pop` | -17.3 | -25.5 | ~ -25.5 | -0.6 | 2.92 s | cut to 3 s, 0.8 s fade |

`firework_pop` cannot reach the old level without crushing the boom. Its peak is already at the
ceiling, and the measure is low because the boom fades into a long crackle. It is also cut from 5.7 s
to 3 s because shells fire faster than the take ends, and the player holds only 4 voices
(`max_polyphony`), so long tails would just be cut off.

Checks on the processed files:

- The script's self-check passes: every file exists, hits its level within 3 dB, and peaks under -1 dBFS (+1 dB Vorbis margin).
- Limiter load: at most 0.12 % of samples (crowd_panic) sit near the ceiling, so it only catches the odd peak.
- Loop wraps: `fire_crackle` step 0.000. `hose_spray` 0.026 of peak, smaller than the median step
  between neighbouring samples inside the hiss (0.050). Neither should click.

## Godot checks (headless, Godot 4.7.2)

1. `--import`: all seven `.ogg` files imported with no errors.
2. A throwaway script checked the `Audio` autoload: all seven keys load as `AudioStreamOggVorbis` with
   the right loop flag (`fire_crackle` and `hose_spray` loop, the rest do not). There are 29 sound keys,
   the same count as before the swap. The script was deleted afterwards.
3. Autopilot (`tools/autopilot.gd`, autoload added to `project.godot` for the run and then removed):
   - `--plan=apocalypse`, 4 runs: 4 of 4 reached the **Apocalypse** ending through "hydrant valve
     stolen, the fire rages, people flee in panic". So the fire, siren, hose, clank and panic all
     played in real runs. No "no sound named" warnings.
   - `--plan=miracle`, 4 runs: 4 of 4 ended **Ordinary**, so the Miracle fireworks never played. This is
     the autopilot's plan or the story rules, not the audio, which changes no game logic.
     **Worth a look before the demo.**
   - Both runs print at exit: "14 ObjectDB instances were leaked" and "4 resources still in use".
     I did not check whether `main` prints the same.

## Risks and open checks

- **Nobody has listened yet.** Picks and levels come from measurements and the Scribe check. Play the
  fire chain once and listen, especially to the screams and the hose loop.
- **Loudness against the music** is not checked by ear. If a sound is off, change its `act_db` in
  `tools/audio_picks_fire.json` and run the script again, or tune the volumes in `fire_chain.gd`.
- **Siren length:** 5 s against 2.97 s before. It is one-shot and the engine parks in that time. Check
  it does not run over the brake at `fire_chain.gd:651`.
- **Fireworks untested in play:** see the Miracle autopilot result above.
- **One scream for everyone:** all latecomers (men, women, the girl) use the same `person_scream`. A
  version per strip would need more takes and a lookup in `_walk_up_and_flee()`.
- **P2 pack not merged:** `audio/p2-sound-pack` (84 sounds) is still not on `main`. This branch copies
  only its `tools/process_audio.py`. Merging both will conflict on that file. Keep this version, which
  adds options and changes no existing behaviour.

## Individual scream (`person_scream`)

**Why:** `_walk_up_and_flee()` sends one villager at a time to the fire, but it replayed the whole
`crowd_panic` clip, so one person sounded like a crowd. It now plays `person_scream`. `crowd_panic`
stays for the first moment, when everyone near the house runs at once.

**Brief:** wordless and frightened, but not high-pitched, not sudden, not sharp.

**Generation:** same flow, `eleven_text_to_sound_v3`, 2 s, `prompt_influence` 0.4, 3 takes, 21 credits.
Prompt: "Single adult person gasping then crying out in fear as they run away, wordless, low-pitched
frightened wail, soft onset, mid-distance, no words".

**Measurements** (pitch = pYIN median of the voiced frames; rise = onset to within 6 dB of the loudest
point, i.e. how sudden it is):

| Take | Rise | Pitch (median / p90) | Voiced | Centroid | HF | Peak |
|---|---|---|---|---|---|---|
| 1 | 151 ms | 415 / 455 Hz | 73 % | 2807 Hz | 0.2 % | -14.0 |
| **2** | 900 ms | 428 / 491 Hz | 51 % | 3187 Hz | 0.3 % | -10.9 |
| 3 | 0 ms | 264 / 279 Hz | 32 % | 2815 Hz | 1.6 % | -0.8 |
| `crowd_panic_1` (for scale) | 174 ms | 634 / 1076 Hz | 66 % | 2159 Hz | 0.4 % | -12.1 |

**Pick: take 2.** It builds up over 0.9 s (a gasp, then the cry), so it is not sudden. Its pitch is well
below the crowd's, and almost none of its energy is above 4 kHz, so it is not sharp. Take 3 is the
lowest, but it starts at full volume (0 ms rise), which is the sudden hit the brief rules out, and it
is mostly breath (32 % voiced). Take 1 rises in 151 ms, faster than wanted.

**Speech check:** ElevenLabs Scribe on take 2 (11 credits) returned an empty transcript, so no words were found.

**Processing:** oneshot, `act_db` -17, a little under the crowd (-16 after limiting). The trim keeps the
build-up: the processed file still takes 0.67 s to reach full level. 2.00 s, peak -1.0 dBFS.

**Code:** `scenes/map/fire_chain.gd:988`, `Audio.sfx(&"crowd_panic")` became `Audio.sfx(&"person_scream")`.

**Checked:** Godot import with no errors, and 3 headless Apocalypse autopilot runs: 3 of 3 reached the
ending through the stolen valve and the panic, with no "no sound named" warning and no script errors.
Not listened to.

Credits for this step: 32 (21 generation + 11 Scribe). Running total for the fire chain work: 338.

### Correction: the first pick was panting, not a scream

Listening showed `person_scream_2` is panting. The measurements above missed that: they checked pitch
and attack, not whether the sound is a voiced scream at all. Two new measures catch it:

- **harmonic**: share of the energy that is tonal (librosa HPSS). A scream is a held voiced tone (high),
  breath and panting are noise (low).
- **held**: the longest unbroken voiced stretch (pYIN). A scream holds its note; panting is short puffs.

`person_scream_2` scores **7 % harmonic, held 0.25 s**: breath.

**Regenerated:** three prompts, 3 takes each (66 credits), `eleven_text_to_sound_v3`, `prompt_influence` 0.6:

| Variant | Prompt | Length |
|---|---|---|
| `scream_man` | Man screaming in terror, one long sustained wordless scream, full voice, mid-pitched, not shrill, mid-distance on a street | 2 s |
| `scream_woman` | Woman screaming in fear, one sustained wordless scream, full voice, warm mid-pitched, not shrill or piercing, mid-distance on a street | 2 s |
| `scream_horror` | Horror movie scream of a terrified person, loud wordless scream rising then trailing off as they run away, mid-pitched, not shrill, slight street reverb | 2.5 s |

| Take | Rise | Voiced (loud part) | Held | Harmonic | Pitch (median / p90) | HF |
|---|---|---|---|---|---|---|
| scream_man_1 | 52 ms | 98 % | 1.65 s | 86 % | 389 / 394 Hz | 0.4 % |
| scream_man_2 | 203 ms | 92 % | 1.16 s | 85 % | 401 / 415 Hz | 0.7 % |
| **scream_man_3** | 197 ms | 97 % | 1.58 s | 79 % | 396 / 420 Hz | 0.5 % |
| scream_woman_1 | 52 ms | 100 % | 1.89 s | 89 % | 1280 / 1396 Hz | 1.4 % |
| scream_woman_2 | 122 ms | 100 % | 1.66 s | 85 % | 1167 / 1194 Hz | 1.7 % |
| scream_woman_3 | 75 ms | 53 % | 0.45 s | 49 % | 959 / 1226 Hz | 2.1 % |
| scream_horror_1 | 168 ms | 86 % | 0.84 s | 90 % | 1137 / 1462 Hz | 0.4 % |
| scream_horror_2 | 0 ms | 100 % | 2.17 s | 86 % | 1181 / 1257 Hz | 1.3 % |
| scream_horror_3 | 215 ms | 88 % | 1.74 s | 80 % | 1258 / 1412 Hz | 0.4 % |
| person_scream_2 (old pick) | 900 ms | 100 % | 0.25 s | 7 % | 425 / 490 Hz | 0.3 % |

Every new take except `scream_woman_3` is a real scream (79 to 90 % harmonic, held over 0.8 s).

**New pick: `scream_man_3`.** A held scream (1.58 s) at about 400 Hz, a third of the pitch of the woman
and horror takes, so it is not high-pitched. It reaches full level in 0.2 s, not instantly (take 1
takes 52 ms), and has almost no energy above 4 kHz. Runner-up: `scream_man_2`. The woman and horror
takes (1100 to 1300 Hz) are the high-pitched screams the brief rules out. They are kept for a later
version per villager.

**Checks:** Scribe found no words (11 credits). Processed as `person_scream` (oneshot, `act_db` -17):
1.94 s, still 80 % harmonic after processing. Godot imports it with no errors and the `Audio` autoload
loads it. The code at `fire_chain.gd:988` is unchanged, since the sound keeps its name.

Credits for the correction: 77 (66 generation + 11 Scribe). Running total for the fire chain work: 415.

### Final picks after listening (2026-11-29)

The team listened and chose by ear:

| ID | Take | Was | Plays |
|---|---|---|---|
| `crowd_panic` | `crowd_panic_3.mp3` | `crowd_panic_1` | `fire_chain.gd:965`, everyone near the house runs at once |
| `person_scream` | `scream_woman_3.mp3` | `scream_man_3` | `fire_chain.gd:988`, each latecomer who walks up and runs |

The man scream is no longer used in the game. Its takes stay in `assets/audio/takes/`.

Processing: `crowd_panic_3` is spikier than take 1, so the limiter holds it at -18.4 dB (target set to
-16.5, peak -0.6 dBFS) instead of -16. `person_scream` from `scream_woman_3` is -17.2 dB, peak -1.7 dBFS,
1.88 s. The single scream now sits about 1 dB above the crowd. If the crowd should stand out more, lower
`person_scream`'s `act_db` in `tools/audio_picks_fire.json` and rerun the script. Raising the
crowd's `act_db` further mostly squashes its screams.

Checked: Godot import with no errors, both keys load as OGG (3.82 s and 1.88 s), and 1 headless
Apocalypse autopilot run reached the ending through the stolen valve and the panic, with no
missing-sound warning. No code changed.
