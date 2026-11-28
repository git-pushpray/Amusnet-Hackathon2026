# Roadmap — Everything Still To Build

This is the full backlog for the walnut run, from the current build to the full design. It extends [GAME_DESIGN.md](GAME_DESIGN.md). Keep both in step: when an item here is built, move its description into the design document and tick it off here.

The code template for every item is in place: search the scripts for `ROADMAP <section>` (for example `ROADMAP 2.4`). Items that change play are behind switches in `scenes/map/roadmap.gd`, all off.

Rules that every item must respect (from AGENTS.md):

- No dialogue, narration or explanatory text. Only short choice labels in the choice ring.
- Every optional interaction gets the flashing white outline. Every hazard must be visible or audible before it can hit.
- Each option's ending is fixed and never shown. The HUD ring shows destiny progress. No numeric score.
- Animal transitions never lock an ending.
- Premature endings are brief and stylized, then the feather tear and reset. No realistic injury.
- 36-hour scope: build Phase 1 first, cut from Phase 4 backwards if time runs out.

## 0. Where the game stands

**Built**

- Opening: crow pecks the walnut, rider crash, walnut lands in the bag, camera hand-off.
- Choices: Bag (Peck / Leave), Cat (Wake / Leave), Balloon cart (Pull / Leave), each with an 8 s timeout.
- About 35 consequences across 5 moments (now, street, crossroad, chase, ending) in `scenes/map/dominoes.gd`.
- 3 crossovers: balloon pops (Wake + Pull), glow art (Pull + Wake), two balloons (Leave bag + Pull).
- Crossroad bus with depth-faked approach, dog brake, paint skid and power line snap.
- 1 premature ending: bus collision (`_crash()` in `scenes/map/street.gd`). The flowerpot only stuns.
- Sewer grate drop, light beam, pigeon steals the walnut, rooftop chase, final rooftop, end credits.
- City lights / destiny tint (`city_lights.gd`), villagers with `react()` moods (`npc.gd`).

**Missing against the design**

- The mouse sequence (the pigeon is a placeholder).
- Option C "careless movement" ending, lost-walnut ending, and the other premature endings.
- Hazards and stakes in the pigeon chase.
- Visible Ordinary outcomes (a timeout currently shows nothing).
- Destiny drift you can see before the rooftop.

## 1. Shared systems

These come first because every later item depends on them.

### 1.1 Choice table (dominoes.gd)

- [ ] Add each new choice to `CHOICES` (label → id) and `SIDE` (option → ending). Labels must be unique on the ring.
- [ ] Add each consequence to `LIST` with its moment and street x, and a matching `_c_<id>(id)` function that calls `_count(id)` when it shows.
- [ ] Add moments: early (x < 700), corner (pizza corner, x 1300–1900) and sewer (mouse scene). Either new queues with `at_sewer()`, or map early/corner onto street with an x position.
- [ ] Raise `STEPS` from 16 to about 40 (13 choices). Re-tune `DO_NOTHING_STEPS` (currently 4) so three timeouts can still win Ordinary.
- [ ] Extend `_allowed()` and `_crossovers()` with the rules in section 3.

### 1.2 Conditional choices

- [ ] Busker coin case is offered only while `crowd` is true.
- [ ] Doorbell is offered only on the Leave-bag route, inside `_deliver_pizza()`.
- [ ] A conditional choice that never appears does not count as a timeout.

### 1.3 Interaction targeting

- [ ] Generalize the "one target per E" rule from `_cat_event()` (the cart wins where it meets the cat) into a single picker: the nearest outlined target wins, ties go to the story-critical one (bag > cat > cart > villagers > props).
- [ ] Narrow the man in green's interaction range to x 690–760 so it never overlaps the cat.

### 1.4 Villager interactions (npc.gd)

- [ ] Give villagers the outline material (`scenes/map/outline.gdshader`) and an active flag like the cat.
- [ ] Add `hold()` and `release()`: stop walking and face the crow while the choice ring is open.
- [ ] Add code-driven reactions until sheets exist: `hop()`, `flip()`, `shake()`, `run_off(dir)`, `wave()`.
- [ ] Let a villager carry a prop sprite (baguette, coffee, mitten) that the crow can take.

### 1.5 Premature-ending framework (street.gd)

- [ ] Change `_crash()` to `_crash(pose: String, sound: StringName, toward_camera := true)` so each ending has its own 0.4–0.8 s beat before the shared feather tear.
- [ ] Add `_lose_walnut()` for endings where the crow survives but the walnut is gone: crow looks around (`34_final_scene_looking_around__crow_only`), then the tear.
- [ ] Add a generic hazard registry: a list of {rect or node, active_when, ending} checked each frame in `_steer()`.

### 1.6 Timeout vignettes

- [ ] In `chosen()`, on timeout, play one small Ordinary moment for that choice (section 7) instead of nothing. Still +4 Ordinary, no extra steps.

### 1.7 Destiny escalation

- [ ] In `at_chase()`, count Apocalypse and Miracle consequences shown so far. Spawn escalation props (section 5) at 10 and 18. These props add no ring steps.

## 2. New interactions

Each row: where it sits, its label, which side each option feeds, and what it needs. Ending sides follow the current convention: fixed per option, never shown.

### 2.1 Man in fur coat — Snatch (villager, x 40–330)

| Option | Side | Consequences |
|---|---|---|
| Snatch | Apocalypse | **early** crow snatches his baguette, he shakes his fist · **street** crumb trail draws pigeons along the pavement · **chase** decoy pigeons join the chase |
| Leave | Miracle | **early** he breaks the baguette and shares it with the girl · **ending** man and girl feed birds below the final roof |
| Timeout | Ordinary | He nibbles his baguette and walks on |

Needs: baguette carried by the villager and then the crow, crumb trail (reuse crumbs), decoy pigeons (section 4.3).

### 2.2 Bird feeder — Peck (prop, park railing near x 500)

| Option | Side | Consequences |
|---|---|---|
| Peck | Apocalypse | **early** seed sprays across the snow · **street** a flock settles on every railing · **chase** more decoy pigeons over the square |
| Leave | Miracle | **early** woman in red cloak tops up the feeder · **ending** sparrows sing on the final roof |
| Timeout | Ordinary | Sparrows peck at the feeder |

Needs: bird_feeder and sparrow (exist), seed spray effect (new), woman_red_cloak walking in from the left.

### 2.3 Girl in winter coat — Return (villager, x 380–640)

| Option | Side | Consequences |
|---|---|---|
| Return | Miracle | **early** crow drops her red mitten back, she waves · **crossroad** she waves the rider safely across · **ending** red mitten waves from the final window |
| Leave | Apocalypse | **early** cold girl cries, mother hurries her off · **crossroad** mother drags her across on red, the bus brakes |
| Timeout | Ordinary | She finds the mitten herself |

Needs: mitten_red (exists), a dropped-mitten moment as she passes, a mother (reuse woman_blue strip), bus brake (reuse bus_brake, bus_delay).

### 2.4 Man in green — Startle (villager, x 690–760)

| Option | Side | Consequences |
|---|---|---|
| Startle | Apocalypse | **street** coffee flies, he yelps and slips · **street** spilled coffee freezes into an ice glaze · **crossroad** bus slides further on the ice (bus_shake, slide offset) |
| Leave | Miracle | **street** he hands his coffee to a shivering stranger · **ending** steaming cups on the final balcony |
| Timeout | Ordinary | He sips and watches the snow |

Needs: coffee_cup, frozen_puddle, villager_slip (exist), steam wisps (new).

### 2.5 Busker coin case — Steal (prop, x 1212, only if the busker plays)

| Option | Side | Consequences |
|---|---|---|
| Steal | Apocalypse | **street** crow snatches a shiny coin, the music stops · **street** the crowd drifts away · **chase** no music, the roofs stay bare |
| Leave | Miracle | **street** busker flips a coin to the kids · **ending** a song drifts up to the final roof |
| Timeout | Ordinary | Busker counts his coins and plays on |

Rules: Steal sets `crowd = false` and removes `pull_festival` if it has not shown yet. Needs guitar_case_coins (exists), coin-in-beak pose (new).

### 2.6 Brick house doorbell — Ring (prop, corner, only on the Leave-bag route)

| Option | Side | Consequences |
|---|---|---|
| Ring | Miracle | **corner** crow rings the bell, the door opens early · **corner** grandma tips the rider a cookie · **ending** grandma waves from her doorstep |
| Leave | Apocalypse | **corner** rider waits on the cold step · **crossroad** he hurries back and cuts in front of the bus |
| Timeout | Ordinary | Grandma opens the door on time |

Needs: brass_bell, door_opening (exist), grandma at the door (new sheet).

### 2.7 Boy in winter coat — Drop (villager, x 1330–1500, snow on a ledge above him)

| Option | Side | Consequences |
|---|---|---|
| Drop | Miracle | **corner** snow lands on him, he laughs and packs a snowball · **corner** snowball fight, kids pour from the alley · **chase** snowmen line the rooftops · **ending** kids wave from the square |
| Leave | Apocalypse | **crossroad** bored boy pelts the bus, the driver flinches · **chase** a snowball cracks a lit window · **ending** broken window by the final roof |
| Timeout | Ordinary | He kicks the snow and waits |

Needs: snow_clump, snowman (exist), snowball projectile, cracked window (new). Creates the snowball hazard (4.8).

### 2.8 Junction box — Peck (prop, crossroad light pole)

| Option | Side | Consequences |
|---|---|---|
| Peck | Apocalypse | **crossroad** sparks, the light jams · **crossroad** bus barrels through at speed (bus_mult 1.5) · **chase** street lamps flicker and fizz |
| Leave | Miracle | **crossroad** lights cycle, a crossing guard waves kids over · **ending** traffic lights twinkle in order below |
| Timeout | Ordinary | The light ticks through its cycle |

Needs: junction_box, spark_burst, lamp_flicker (exist), crossing guard (reuse a villager strip). Makes the live cable hazard possible.

### 2.9 Sewer valve — Turn (mouse sequence)

| Option | Side | Consequences |
|---|---|---|
| Turn | Miracle | **sewer** mouse turns the valve, the pipes groan · **chase** warm steam rises from the square's manholes · **chase** people linger and dance in the steam · **ending** steam curls over the lit square |
| Leave | Apocalypse | **sewer** pressure builds behind the valve · **chase** a pipe bursts, icy flood on the square · **ending** frozen square below the final roof |
| Timeout | Ordinary | Pipes drip and hum |

Needs the mouse scene (section 6), manhole_cover (exists), steam and flood effects (new).

### 2.10 Roof snow ledge — Knock (prop, mid pigeon chase)

| Option | Side | Consequences |
|---|---|---|
| Knock | Apocalypse | **chase** crow knocks the snow loose · **chase** snow buries a parked car, alarms chain down the street · **ending** alarms still wailing below |
| Leave | Miracle | **chase** snow slides into a kids' sled ramp · **ending** sled tracks across the square |
| Timeout | Ordinary | Snow slides off by itself, harmless |

Needs: sled (exists), parked car with alarm lights, snow-slide effect (new). The pigeon waits on its perch while the ring is open.

## 3. Crossovers

Add to `_crossovers()` (and `MEET_SIDE`). Each fires when the later of its two choices is made.

| Id | Trigger | Side | What shows |
|---|---|---|---|
| meet_balloon_pops | Wake, then Pull | Apocalypse | Built |
| meet_glow_art | Pull, then Wake | Miracle | Built |
| meet_two_balloons | Leave bag + Pull | Miracle | Built |
| meet_swarm | Snatch + Peck bag | Apocalypse | Two bread piles: a swarm blots out the chase sky |
| meet_dozens | Peck feeder + (Snatch or Peck bag) | Apocalypse | The thief is one pigeon among dozens |
| meet_anomaly | Startle + Wake | Apocalypse | Hot coffee hits the glow paint, an anomaly orb rises |
| meet_scarf_back | Return + Leave cat | Miracle | The girl catches the blowing scarf and returns it |
| meet_warm_busker | Leave green + Pull, dog not hiding | Miracle | The warmed busker plays on, the party starts sooner |
| meet_ice_spin | Startle + Leave cart | Apocalypse | The bus runs the red on ice and spins |
| meet_blackout | Peck box + Wake | Apocalypse | Jammed junction and cut line: the whole block blacks out |
| meet_steam_dance | Turn + busker still playing | Miracle | The busker plays in the steam, dancing spreads |
| meet_scarf_snowman | Drop + Leave cat | Miracle | The square's snowman wears the red scarf |
| meet_snow_fort | Knock + Drop | Miracle | The falling snow becomes the kids' fort |

Special rule: Steal cancels `crowd` and the festival roofs.

## 4. Premature endings and hazards

All end in the feather tear and reset. Each must be telegraphed (seen or heard) first.

| # | Ending | Active when | Telegraph | Ending beat | Crow pose |
|---|---|---|---|---|---|
| 4.1 | Bus collision | Always | Horn, engine swell, headlights | Built | 31_cartoon_collision_reaction |
| 4.2 | Obstacle collision ("Option C") | Always | Lamps and signs are solid art | Fast hit → crash; slow hit → `stun()` | 31_cartoon_collision_reaction |
| 4.3 | Lost walnut | Any decoy source (Snatch, Peck feeder, Peck bag) | Pigeon pulls ahead; walnut sparkle only on the real thief | More than ~300 px behind for 3 s → pigeon escapes off screen | 34_final_scene_looking_around__crow_only |
| 4.4 | Live cable | Wake (bus skid), Leave cart (balloon short) or Peck box | Fizzing cable_spark_end, crackle loop | Zap flash, crow puffs up | New: zap pose |
| 4.5 | Anomaly orb | Startle + Wake, or Apocalypse ≥ 18 by the chase | Hum, purple pulse | Crow warps (shader), tear | 33_reacting_to_surreal_anomaly |
| 4.6 | Bunting tangle | Festival roofs (Pull, not stolen) | Bunting strung between two roofs | Crow wrapped, walnut drops away | 32_tangled_in_decorations |
| 4.7 | Cat ambush | Wake | Glowing cat crouched on a chase roof, tail flick, meow | Swipe, crow flees without the walnut | 30_surprised_reaction |
| 4.8 | Snowball hit | Boy Drop or Leave | Kids winding up, whoosh | Snowball thud, crow tumbles | 31_cartoon_collision_reaction |
| 4.9 | Flush gate | Mouse sequence | Rumble, water sound from the left | Gate closes, mouse washed back | New: mouse flee |
| — | Flowerpot | Wake | Cat on the railing | Stun only, not fatal | Built |
| — | Pigeon swarm | Snatch + Peck bag | Dark flock | Visual only, raises 4.3 risk | — |

Implementation:

- [ ] Hazard registry in street.gd (1.5) so each ending is one entry plus its beat.
- [ ] Decoy pigeons: 2–6 extra pigeons using pigeon_fly / pigeon_perched_idle that hop between perches near the thief. Only the thief has the walnut sparkle.
- [ ] Distance/time tracker in `_chase_pigeon()` for 4.3.
- [ ] Hit rects on lamp posts and shop signs in the street and chase layers for 4.2.

## 5. Destiny escalation props

Placed in the chase and rooftop layers once the threshold is passed. No ring steps. All assets exist in `assets/city/destiny/` and are currently unused.

| Threshold | Apocalypse | Miracle |
|---|---|---|
| 10 consequences | crack_crimson on walls, debris_floating over roofs | confetti_snow falling, lantern_red on lines |
| 18 consequences | rift_crimson in the sky, lamp_bent_violet street lamps, window_eerie | festival_stall_small in the square, extra fairy_lights |

- [ ] Add a slow tint ramp in `city_lights.gd` tied to the same counts.
- [ ] Villager `react()` already exists: call it at the 10 threshold, not only from specific consequences.

## 6. Mouse sequence

The largest missing piece. Minimum version below; it can feed back into the existing pigeon steal.

### 6.1 Flow

1. Walnut drops through the grate (built), crow lands and looks down (built), light beam finds the walnut (built).
2. A mouse runs in and catches the walnut. Camera eases onto the mouse; control transfers.
3. One sewer screen: ledges, pipes, a drip, the valve choice (2.9), the flush gate hazard (4.9).
4. The mouse loses the walnut. It rolls into an updraft or a bucket and goes up a drain.
5. The walnut pops out of a street drain. Camera moves up; the pigeon steal (built) or the crow takes over.

### 6.2 Systems

- [ ] New scene `scenes/map/sewer.tscn` and `sewer.gd`, or a sewer layer under the street at `UNDER`.
- [ ] Ground platformer controller: run, jump, carry, push. Gravity, coyote time and simple tile collisions.
- [ ] Camera transitions crow → mouse and mouse → crow, reusing the existing down-move and the `_pan_to_crow()` pattern.
- [ ] Transitions must not change destiny (design rule).
- [ ] Optional: mouse-meets-cat ending (design doc "Cat encounter").

### 6.3 Art (none exists yet)

See section 8.2.

## 7. Timeout vignettes

One small moment each, +4 Ordinary, no other steps. Mostly idle sheets plus prop tweens.

| Choice | Vignette |
|---|---|
| Bag | Rider whistles and rides on |
| Cat | She rolls over and sleeps on (reuse cat_sleep) |
| Balloon cart | Seller sells one balloon to a passer-by (reuse seller_offer_balloon) |
| Man in fur coat | He nibbles his baguette |
| Bird feeder | Sparrows peck at the feeder |
| Girl | She picks up her mitten |
| Man in green | He sips his coffee |
| Busker | He counts his coins |
| Doorbell | Grandma opens the door on time |
| Boy | He kicks the snow |
| Junction box | The light cycles normally |
| Sewer valve | Pipes drip |
| Roof snow | Snow slides off harmlessly |

## 8. Sprites and animations

Conventions already used in the project:

- Crow: 48×48 cells, horizontal strips in `assets/crow/`, listed in `assets/crow/manifest.json`.
- Consequence sheets: horizontal strips in `assets/consequences/`, each registered in `sheets.json` as `{"w", "h", "frames", "play": "once" | "loop"}`.
- People: 48×64 cells (villagers, grandma, seller, artist), drawn at 0.65 for villagers and `PERSON_GROW` 1.3 for brief sheets.
- Rider: 96×80 cells. Crash cells 184×100.
- Cat: 64×64 cells at `CAT_SCALE` 0.4; brief cat sheets 32 px tall.
- Pigeon: 32×32 cells.
- Dog: 40×32 brief sheets.
- Static details: `assets/city/details/` (mostly 32×32). Destiny props: `assets/city/destiny/`.

### 8.1 Crow (48×48)

| Sheet | Frames | Play | Use |
|---|---|---|---|
| 38_snatching_item | 6 | once | Snatch baguette, Steal coin, take mitten |
| 39_carrying_item | 6 | loop | Flying with baguette or mitten (or reuse 29_flying_with_walnut__crow_only plus a prop sprite) |
| 40_dropping_item | 4 | once | Return mitten |
| 41_pecking_box | 6 | once | Junction box, bird feeder, doorbell (or reuse 22_pecking_delivery_bag) |
| 42_pushing_snow | 6 | once | Boy's ledge, roof snow ledge |
| 43_zapped | 6 | once | Live cable ending |

Built and usable: 30_surprised_reaction, 31_cartoon_collision_reaction, 32_tangled_in_decorations, 33_reacting_to_surreal_anomaly, 34_final_scene_looking_around.

### 8.2 Mouse (new set, suggested 32×32)

| Sheet | Frames | Play |
|---|---|---|
| mouse_idle | 6 | loop |
| mouse_run | 8 | loop |
| mouse_jump | 6 | once |
| mouse_land | 4 | once |
| mouse_catch_walnut | 8 | once |
| mouse_run_with_walnut | 8 | loop |
| mouse_push | 6 | loop |
| mouse_turn_valve | 8 | once |
| mouse_lose_walnut | 6 | once |
| mouse_flee | 6 | once |
| mouse_washed_away | 6 | once |

Sewer art: tiles (brick wall, ledge, pipe straight/bend, grate light shaft), valve wheel (2 states), flush gate (open → closed, 6 frames), water flow loop, drip loop, steam puff loop.

### 8.3 Villager reactions (48×64, one set per villager or shared)

| Sheet | Frames | Play | Who |
|---|---|---|---|
| `<npc>`_startled | 6 | once | Fur man, man in green, boy |
| `<npc>`_shake_fist | 6 | loop | Fur man |
| `<npc>`_wave | 6 | loop | Girl, fur man, kids |
| `<npc>`_cry | 6 | loop | Girl |
| `<npc>`_share_bread | 8 | once | Fur man |
| `<npc>`_sip_coffee | 6 | loop | Man in green |
| `<npc>`_throw | 6 | once | Boy |
| `<npc>`_pack_snowball | 6 | once | Boy |
| `<npc>`_laugh | 6 | loop | Boy, kids |
| `<npc>`_dance | 8 | loop | Steam dance, festival |
| mother_drag_child | 8 | loop | Girl Leave |
| crossing_guard_wave | 6 | loop | Junction box Leave |
| grandma_door_tip | 8 | once | Doorbell Ring |
| busker_stop | 4 | once | Coin Steal |
| busker_flip_coin | 6 | once | Coin Leave |

Fallback: code-driven hop, flip, shake and tilt on the existing walk/idle strips (section 1.4).

### 8.4 Props and effects

| Sheet | Size | Frames | Play | Use |
|---|---|---|---|---|
| seed_spray | 32×32 | 6 | once | Feeder Peck |
| coffee_spill | 32×32 | 6 | once | Startle |
| ice_glaze | 64×16 | 4 | once | Startle, frozen flood |
| steam_wisp | 32×48 | 8 | loop | Coffee, manholes |
| snowball_fly | 16×16 | 4 | loop | Boy |
| snowball_splat | 32×32 | 5 | once | Boy, hazard 4.8 |
| snow_clump_fall | 32×32 | 6 | once | Boy's ledge |
| roof_snow_slide | 64×32 | 8 | once | Roof snow ledge |
| window_crack | 32×32 | 4 | once | Boy Leave |
| car_parked | 64×32 | 1 | — | Roof snow Knock |
| car_buried_alarm | 64×40 | 6 | loop | Roof snow Knock |
| coin_spin | 16×16 | 6 | loop | Busker coin |
| mitten_drop | 16×16 | 6 | once | Girl |
| baguette_carried | 32×16 | 1 | — | Fur man / crow |
| junction_sparks | 32×32 | 6 | loop | Junction box |
| traffic_light_jam | 16×48 | 4 | loop | Junction box |
| pipe_burst_flood | 96×32 | 8 | once | Valve Leave |
| snow_fort | 64×32 | 1 | — | Crossover |
| pigeon_swarm | 128×64 | 8 | loop | Crossover |
| anomaly_orb_pulse | 64×64 | 8 | loop | Hazard 4.5 (animate the existing orb) |
| cat_swipe | 64×32 | 6 | once | Hazard 4.7 |
| cable_zap_flash | 64×64 | 5 | once | Hazard 4.4 |

Already present as static details: baguette, coffee_cup, mitten_red, bird_feeder, sparrow, guitar_case_coins, top_hat_coins, brass_bell, junction_box, snow_clump, snowman, sled, frozen_puddle, manhole_cover, icicle_single.

### 8.5 PixelLab

The pixellab MCP server is configured locally. When generating:

- Match the existing palette and outline weight. Use an existing sheet (for example `villager_slip.png` or `01_perched_idle.png`) as the style reference.
- Keep the cell sizes above so the anchors (`FEET`, `MID`, `PIGEON_FEET`, `FOOT_FEET`) still line up.
- Register every new consequence sheet in `sheets.json` and every new crow sheet in `assets/crow/manifest.json`.

## 9. Audio

Existing in `assets/audio/sfx/`: balloon squeak, bike brake, bus engine and horn, cat meow, crash boing, crow caw/flap/peck, destiny stingers, distant apocalypse/miracle, dog bark, glass shatter, paint spill, UI choice open/pick, walnut bounce/grate/roll.

To add:

- [ ] Coin clink (Steal, coin flip)
- [ ] Doorbell
- [ ] Coffee splash and yelp-free surprise sound (no voices)
- [ ] Snowball whoosh and thud
- [ ] Car alarm loop
- [ ] Electric crackle loop and zap (live cable, junction box)
- [ ] Cable snap (replace the glass_shatter placeholder in `_snap_power_line()`)
- [ ] Smash (replace the placeholder in `_c_wake_flowerpot()`)
- [ ] Steam hiss loop, valve creak, pipe burst, flush rumble
- [ ] Anomaly hum
- [ ] Pigeon swarm wingbeats
- [ ] Mouse footsteps and squeak
- [ ] Busker music loop that can stop on cue
- [ ] Music layers per destiny that swell at the escalation thresholds

## 10. Polish and balance

- [ ] Re-tune `STEPS`, `DO_NOTHING_STEPS` and escalation thresholds by playtesting. Check that every ending is reachable and that timing out three or more choices gives Ordinary.
- [ ] Check spacing: no two outlined targets within reach at the same time, and street consequences at least `NEXT_GAP` apart.
- [ ] Make sure every hazard is seen or heard at least 1 s before it can hit.
- [ ] Debug panel: buttons to set any choice and jump to each moment and each premature ending.
- [ ] Update GAME_DESIGN.md → "Consequences" and "Premature Endings" as items land.
- [ ] Fill in contributor names in the end credits.

## 11. Build order

**Phase 1 — core (do first)**

- Shared systems: 1.1, 1.3, 1.5, 1.6, 1.7.
- Obstacle collision (4.2) and live cable (4.4).
- Decoy pigeons and lost walnut (4.3).
- Escalation props (section 5).
- Timeout vignettes (section 7).

**Phase 2 — villagers**

- Villager interaction support (1.4).
- Fur man, girl, man in green, boy (2.1, 2.3, 2.4, 2.7).
- Their crossovers and the snowball hazard (4.8).

**Phase 3 — more props and endings**

- Bird feeder, busker coin, doorbell, junction box, roof snow (2.2, 2.5, 2.6, 2.8, 2.10). Conditional choices (1.2).
- Bunting tangle, anomaly orb, cat ambush (4.5–4.7).

**Phase 4 — mouse**

- Mouse scene, controller, transitions, valve, flush gate (section 6, 2.9, 4.9).

Scope warning: the full list is well past the 36-hour budget. Phases 1 and 2 give 3 polished premature endings, 7 choices and visible destiny drift, which already meets the hackathon target in GAME_DESIGN.md. Cut from Phase 4 backwards.
