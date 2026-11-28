# Quality-of-life lane: interaction, movement feel, consequence pacing

Branch `qol/interaction-and-pacing`, based on `main` at `5339e0d` (the winter map and 69 consequence sheets).
Date: 2026-11-28. Scope: the QoL lane of the parallel sprint. It covers player interaction, movement feel, consequence pacing, and the wiring and sequencing of existing assets.

This document explains what was changed, why, and how each change works. It also covers how the changes were verified, what was not verified, and where this lane meets the other lanes.

## Summary

| Commit | Label | What it fixes | Files |
|---|---|---|---|
| `5e65d80` | QoL 1/7 | E confirms the choice ring; A/D select | `scenes/ui/choice_ring.gd` |
| `1e790be` | QoL 2/7 | One cart rule on both bag routes; one target per E press | `scenes/map/street.gd` |
| `beb338b` | QoL 3/7 | `dog_hiding` decided at the Wake choice, so outcomes no longer depend on timing | `scenes/map/dominoes.gd` |
| `f7081e9` | QoL 4/7 | Crow flies to the moving bag and pecks on the contact frame; bell, pizza box and brake sequenced | `street.gd`, `dominoes.gd` |
| `e1f1368` | QoL 5/7 | Shorter idle gaps around the causal beats | `street.gd`, `dominoes.gd` |
| `d9bbfc3` | QoL 6/7 | Paint pawprints behind the cat; the cat leaves along the roof line, off screen | `dominoes.gd` |
| `fc980e7` | QoL 7/7 | A stun only hands back control it took | `street.gd` |

Each commit holds one fix, compiles on its own (checked with Godot 4.7.2 headless), and has a commit message with the problem, the change and the lane it belongs to.

The three destinies, the scoring rules and the Ordinary tie rule are unchanged. One scoring change was agreed: Pull-then-Wake no longer counts an off-screen dog hide (see QoL 3/7).

## The game flow these changes touch

The street story runs in `street.gd` `_story()` as a chain of coroutines:

1. Opening: the crow pecks the walnut onto the delivery rider's bag. The player gets control.
2. **Bag choice** (`_bag_event`): Peck or Leave.
   - **Peck route**: up to three pecks, then the rider brakes and the walnut drops (`_peck_bag`). The cat bats it on (`_cat_arrives`), and it rolls to the balloon cart (`_balloon_event`, the **Pull** choice).
   - **Leave route**: the rider carries the walnut to the crossroad (`_run_the_light`). The crow can still pull a balloon as it passes (`_balloon_pass`).
3. **Cat choice** (`_cat_event`): Wake or Leave. It runs in parallel with the rest of the story until it is answered.
4. Crossroad bus, sewer reveal, pigeon chase, rooftop ending.

Each choice goes through `_offer()`. That opens the choice ring (`choice_ring.gd`), slows the world through the HUD clock (`character_frame_hud.gd`), and reports the answer to `dominoes.gd` `chosen()`. That function schedules the consequences. Each consequence adds one destiny step when it is actually on screen (`_count`).

## Changes in detail

### QoL 1/7: E confirms the choice ring, A/D select

**Problem.** `choice_ring.gd` `_input` confirmed only on Enter, Space, 1/2 or a mouse click, and only the arrow keys changed the selection. Players open a choice with **E** and naturally press E again: nothing happened. If they then pressed Space, they got the preselected option, which is **Leave**. This matches the reports of the "menu glitch" and of E "failing" at the cart. A scripted run had passed because the script picked options directly, never through the keyboard.

**Change.** In `_input`, E confirms and A/D select left and right, alongside the existing keys. A, D and E are matched on the physical key, the same way the crow's WASD and the `interact` action are, so the keys don't change with the keyboard layout. Leave stays preselected, as the team decided.

**How it works.** `var key: Key = event.physical_keycode if event.physical_keycode in [KEY_A, KEY_D, KEY_E] else event.keycode`, then the existing `match` with the extra keys added.

### QoL 2/7: one cart rule, one target per E press

**Problem 1: the two bag routes used different proximity rules for the cart.**
- Peck route (`_balloon_event`): `|crow.x - walnut.x| < 120` **and** `crow.y >= GROUND - 30`, so the crow had to be low.
- Leave route (`_balloon_pass`): 2D distance from the crow's centre to `cart.position`. The cart sprite is `centered = false`, so that point is its **top-left corner** (1026, 160), which favours a high approach.

A player who flew up to the balloons on the Peck route got no outline, and E did nothing. **Confirmed** with a headless driver on the old code: approaching the cart from above (1058, 150) on the Peck route never opened the Pull ring, on both the Wake and the Leave-cat runs.

**Problem 2: the cat and the cart could listen to the same E.** `_cat_event` keeps polling until the cat is answered. Where its zone met the cart's zone, the target E chose depended on which coroutine the `ticked` signal resumed first.

**Problem 3: the E that confirms a ring could open the next one.** With QoL 1/7, E confirms. Confirmation happens in `_input`, and the waiting coroutine resumes on that same frame. If it gave control straight back (for example "Leave cat"), a cart loop checking `Input.is_action_just_pressed("interact")` later in that frame would open the cart ring at once.

**Changes.**
- New `_near_cart()`: the crow's centre within `CART_REACH` (120 px) of the cart's **visual centre** (`cart.position + cart.get_rect().size * 0.5`), low or high. Both `_balloon_event` and `_balloon_pass` use it.
- In `_balloon_event`, the outline is now set **before** the E check, so whenever the outline shows, E works.
- `_cat_event` measures from the crow's centre (`_crow_centre()`, the same point the other checks use) and stays quiet while `_near_cart()` is true. Otherwise it keeps listening, so the player can still go back and Wake the cat after pulling a balloon (the Pull-then-Wake crossover).
- `_offer()` stores `_ring_closed_frame = Engine.get_process_frames()` when a ring closes. `_interact_pressed()` ignores E on that frame.

### QoL 3/7: `dog_hiding` decided at the Wake choice

**Problem.** `dominoes.dog_hiding` decides whether Pull starts the dog chase, the busker and the bus stopping for the dog. It became true only when the `wake_dog_hides` beat actually played. That beat was 4th in the street queue: `FIRST_GAP 2.0 + 3 × NEXT_GAP 2.5 = 9.5 s` after Wake. The queue clock also nearly stops while a ring is open (time scale 0.05). The outcome therefore depended on how fast the player pulled:

| Route on `5339e0d` | Result |
|---|---|
| Peck → Wake → wait for the dog → Pull | Apocalypse, bus skids, no stop for the dog |
| Peck → Wake → immediate Pull | Apocalypse with **both** the skid and the dog-stop flags, and two tweens fighting over the dog |

**Change.**
- `wake_dog_hides` moves from the street queue to a `now` beat. `chosen()` runs it the moment Wake is picked, which sets `dog_hiding = true` at once.
- The visible part waits until the bolting cat passes the dog (`street.cat.position.x >= dog.position.x`, about 1.2 s after the cat jumps up). Then the dog walks behind the cart and cowers, as before. The story reads "the cat dashes past, the dog hides".
- `_allowed()` skips `wake_dog_hides` when the cart was already pulled: by then the dog has run off after the balloon. **Agreed scoring change:** Pull-then-Wake no longer counts that off-screen beat, so that route scores one Apocalypse step lower than before.

**Result (headless driver).**

| Route | dog_hiding | bus_skids | bus_stops_for_dog | Ending |
|---|---|---|---|---|
| Peck → Wake → wait 10 s → Pull | true | true | false | Apocalypse |
| Peck → Wake → immediate Pull | true | true | false | Apocalypse |
| Peck → Leave cat → Pull | false | false | true | Miracle |

### QoL 4/7: crow peck, rider one-shots and the pizza box

**Problem: the crow snapped to the bag.** `_peck_jolt` and `_peck_bag` tweened the crow up to 108 px in 0.2 s or 0.35 s, about 540 px/s against a flight speed of 90. They aimed at a point computed once while the bike kept moving at 30 to 100 px/s. The bump, jolt and walnut hop fired on frame 0 of `22_pecking_delivery_bag`, before the beak reached the bag (`PECK_HIT = 4`).

**Changes to the peck.**
- `BAG_REACH` 108 → 72. The outline and E use the same range, so an outline still means E works.
- New `_bag_spot()`: the hover point beside the bag, read live from the bike's current position.
- New `_peck_contact()`, shared by both peck functions:
  1. lifts the crow into flight if it was on the ground;
  2. flies it to `_bag_spot()` at `PECK_FLIGHT` (240 px/s), between 0.08 s and 0.3 s, with a `tween_method` that re-reads the moving bag every frame;
  3. starts the peck animation and runs `_stay_on_bag()`, which keeps the crow on the bag each tick until another animation replaces the peck;
  4. waits for `PECK_HIT`, then increments `bag_pecks` and emits `bag_pecked(count)`.
- `_peck_jolt` and `_peck_bag` call `_peck_contact()` first. The jolt, the walnut hop and the hard brake now start on the contact frame. In `_peck_bag`, the rider keeps rolling at `BAG_SPEED` during the approach and stops (`ride_to = biker.position.x`) on contact.

**Problem: rider one-shots collided.** `_c_peck_bell` (+0.2 s) and `_c_peck_crumbs` (+0.6 s) ran on timers after the Peck choice, not on contact. While a one-shot played, `rider_busy` deferred any other rider animation. A quick third peck's brake could be swallowed. In `_rider_wonders`, the getting-off animation could be deferred and then overwritten by `bike_parked`. When the pizza sheet ended, the box vanished from the rider and a separate open box popped in at a different spot.

**Changes to sequencing.**
- `_c_peck_bell` waits for the first `bag_pecked`.
- `_c_peck_crumbs` waits until `bag_pecks >= 2`. That is the second jolt on a three-peck run, or the brake on a run where the rider reaches the cutoff after one peck. Every Peck route has at least two contacts, so the box always falls.
- The box with existing art only. `rider_pizza_box_falls` plays, then a closed box (`assets/city/details/pizza_box.png`) appears where the sheet's last frame leaves it: `(-23, -15)` from the rider's wheels, measured from the sheet. It turns from -0.6 to 0.3 rad as it falls (`_drop`), lands, switches to `pizza_box_open`, puffs, and the crumbs appear.
- Pigeons: measured from `pigeon_peck_ground`, the beak reaches about 7 px ahead of the feet at scale 0.6. Before, the birds landed at box −12, −1 and +10, with the crumbs at +5.5 to +12.5. Now two birds land just left of the crumbs facing right and one lands right of them facing left (flipped), so all three heads reach the crumbs. The feet were already on the ground.
- `rider_once` only resumes a looping animation after a one-shot. A finished brake is not replayed.
- `_peck_bag` waits for any playing one-shot before the final peck, so the brake always shows.
- `_rider_wonders` waits until `rider_busy` is false before the rider gets off.

### QoL 5/7: pacing

**Problem.** Long idle gaps sat around the beats that carry the story: street consequences were 2.5 s apart, and the sewer reveal held the screen for about 6.3 s. Consequences still waiting when the chase starts are flushed off camera by `at_chase()`, so a long queue meant counted but unseen beats.

**Changes.**
- `dominoes.gd` `NEXT_GAP` 2.5 → 1.5 s. The order of the street beats is unchanged.
- `street.gd` `_story()` step 7: camera sink 3.0 → 2.0 s, dark hold 1.0 → 0.4 s, hold after the light 0.8 → 0.4 s. **The beam and light tweens are not touched** (lighting lane).
- `PIGEON_SPOOK` 56 → 72 px: the pigeon flies on to the next perch sooner, which makes the seven stops feel less repetitive. **The perch list is unchanged** (map lane, see Follow-ups).

### QoL 6/7: cat continuity

**Problem.** After the flowerpot, the woken cat climbed straight up, ran diagonally from y 38 to y 52 regardless of the roofs, and `hide()` made it vanish at x 1420, which is on screen while the crow is at the cart. The paint the cat ran through didn't show on it.

**Changes.**
- `_paw_trail(cat)`, started in `cat_flees`: drops a glowing pawprint (`glow_pawprints`, existing art) every 12 px behind the bolting cat, from the paint cans to the alley ladder.
- `_cat_exit(cat)`, the cat part of `_c_wake_flowerpot` after the pot beat, moved into its own function:
  - climbs to the cafe roof as before;
  - runs right at 80 px/s, with its paws following the roof line under it (`_roof_at(x, fallback)`), easing up and down at 120 px/s between buildings;
  - hides only once it is past the right edge of the view (camera centre + 260) or the map's right limit.
- `_roof_at` reads the highest opaque pixel of the building art under x (the same rule as `_roof_y`). It caches each building's image in `_roof_images`, so it never copies a texture more than once per building.
- The pot fall, the smash and the hit test are unchanged (KO lane).

### QoL 7/7: stun and control handback

**Problem.** `stun()` (the flowerpot hit) always set `control = true` after 1.2 s. If the hit landed during a scripted move (a tug, a peck, a choice), the player got the crow back in the middle of the script.

**Change.** `stun()` remembers whether the player had control when it hit and only gives it back in that case. Who gets hit, and when, is unchanged (KO lane).

## Verification

### What was run

All runs used Godot 4.7.2 headless on a **copy of the project in a temporary folder**, so the checkout's `.godot/` import data was not touched.

1. **Compile check of every commit.** Each intermediate commit's `street.gd`, `dominoes.gd` and `choice_ring.gd` were loaded and `can_instantiate()` checked: all true.
2. **Route driver.** A temporary `SceneTree` script (not committed):
   - starts the game through the main menu's `play()`;
   - places the crow at each target, presses `interact`, and answers each ring in code (`ring._select(i)` then `ring.confirm()`);
   - follows the walnut through the bus, the sewer and the pigeon chase to the rooftop;
   - prints the choices, the flags, the leading destiny and the consequences in the order they were shown;
   - runs at `--fixed-fps 60`. It approaches the cart **from above** on purpose, the approach the old rule refused.

| Route | Reaches rooftop | Pecks | Flags | Ending |
|---|---|---|---|---|
| A: Peck → Wake → wait 10 s → Pull | yes | 3 | hiding, skid, no stop | Apocalypse |
| A-imm: Peck → Wake → immediate Pull | yes | 3 | hiding, skid, no stop | Apocalypse |
| B: Peck → Leave cat → Pull | yes | 3 | no hiding, no skid, stop | Miracle |

3. **Baseline.** The same driver on the unchanged `5339e0d` scripts stalled at the cart on both the A-imm and B routes. A high approach never opened the Pull ring. This confirms the cart finding.

### Not verified yet

- **How it looks:** the peck flight, the box tumble, the pigeon heads on the crumbs, the cat's run along the roofs and the pawprints. The driver checks flow and flags, not pictures.
- **Pressing E to confirm a ring.** The driver answered rings in code.
- **Real keyboard timing on the demo machine.** The driver's 80 to 90 s per route uses teleporting and is not presentation time.
- **The perched pigeon's walnut** may drift on `pigeon_perched_idle` frames 2 and 3 (not checked).

### Acceptance checks before the demo

Play these on the demo machine with a real keyboard:

1. **Route A (live demo):** Peck the bag three times (E, E to confirm, then E twice more), Wake the cat, Pull the cart, then go through the crossroad, sewer and chase to the rooftop. Expect: bell on the first peck, the box falling on the second, a brake on the third, the dog hiding as the cat runs past, the bus skidding, an Apocalypse panorama. Time it.
2. **Route B (comparison):** restart and make the same bag and Pull choices, but Leave the cat. Stop once the bus brakes for the dog.
3. **Edges:**
   - let the timer run out at the cat and at the cart (counts as Ordinary);
   - pick Leave at each ring with A then E;
   - approach the cart low and high, from both sides;
   - peck once and let the rider reach the cutoff;
   - Leave the cat with E while standing near the cart: no second ring should open.

Target: route A within about 2:30 and route B within about 1:00, to fit five minutes with the pitch.

## Ownership and merging

The lane boundaries from the sprint brief were kept:

- **Not touched (lighting lane):** light sources, the beam and light tweens, the blackout, `_crash` and the shatter, `_lamp`, `_relight`, `_flicker`, `_c_wake_blackout`, `_c_pull_festival`.
- **Not touched (map and KO lane):** map constants, the perch list, the bus collision, the pot hit test.
- **Not touched (art lane):** no new sprites. Only existing assets are used.

**Known merge conflict with `origin/lighting`.** A test merge (`git merge-tree`) of this branch with `origin/lighting` conflicts in one place, `street.gd` `_story()` step 7:

```
this branch:  down.tween_property(camera, "position:y", UNDER.y - 75.0, 2.0).set_trans(Tween.TRANS_SINE)
lighting:     down.tween_property(camera, "position:y", UNDER.y - 75.0, 3.0).set_trans(Tween.TRANS_SINE)
              city_lights.sewer(true, 3.0)
```

Resolution: keep both lines and match the durations, so the sewer darkening still follows the camera:

```
down.tween_property(camera, "position:y", UNDER.y - 75.0, 2.0).set_trans(Tween.TRANS_SINE)
city_lights.sewer(true, 2.0)
```

`dominoes.gd` merged without conflicts in that test. `origin/lighting` also contains `6fdef3a`, "Play at least three consequences immediately after every choice". After that merge, check that `NEXT_GAP` and the `now` `wake_dog_hides` beat still behave as described here.

## Follow-ups (not done in this branch)

| Item | Needs | Why it was left |
|---|---|---|
| Cut the pigeon chase from 7 to 5 perches by dropping the two low repeat stops (2596,170) and (2756,170) | Map teammate's agreement | Perches are map anchors |
| A ginger `cat_glow_sit` (and a check of `cat_sleep_chimney`) so the ending cat matches the ginger street cat | PixelLab | Today's ending cat is dark violet; a tint cannot fix it |
| Optional `cat_bolt` with paint on the paws | PixelLab | Pawprints cover it for now |
| Doorstep pizza handoff on the Leave-bag route | A recipient sprite, more time | It would hold the rider inside `_run_the_light` and delay the chase |
| NPC contact shadows | Lighting owner confirms it is separate | Shadows are in the lighting lane |
