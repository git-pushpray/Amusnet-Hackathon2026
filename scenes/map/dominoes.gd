extends Node2D
## The butterfly effect. Each option of each choice sets off a fixed list of consequences, and only
## when one happens on screen does it add one step to the ending it belongs to. Doing nothing (letting
## the clock run out) adds to Ordinary.
##
## Domino chains: every consequence of an option is one chain that starts the moment it is chosen,
## played in LIST order, so each choice is felt at once. Each link starts as soon as the one before it
## has shown, after a beat that gets shorter the more has happened, and no more than MAX_LIVE play at
## once. A link whose spot is still ahead waits there until it is on screen while the chain goes on.
## Crossroad, chase and ending consequences fire at the choice too: what they change stays (the bus is
## set up, the roofs light, the final roof is dressed), so it is seen again on the way. Only AT_PLACE
## waits for its place. Chains from different choices run side by side.
##
## Good and evil are fixed per option, never shown:
##   bag:  Peck = Apocalypse, Leave = Miracle
##   cat:  Wake = Apocalypse, Leave = Miracle
##   cart: Pull = Miracle,    Leave = Apocalypse
##
## The art is the 69 sheets of the animation brief in assets/consequences (sheets.json gives each
## sheet's cell size, frame count and play mode), placed on the winter city map's buildings.

const DETAILS := "res://assets/city/details/"
const DESTINY := "res://assets/city/destiny/"
const NPC := "res://assets/city/npc/"
const ANIM := "res://assets/consequences/"
const PERSON_GROW := 1.3          # people are drawn 1.3x their sheet size, matching the villagers in npc.gd
# ROADMAP 1.1 / 10: with the 13 choices live the ring is 40 steps (it was 16 for 3 choices). A timeout
# keeps its old share, a quarter of the ring, so three timeouts can still win Ordinary. Tune by playtest.
const STEPS := 40                # ring steps for a full destiny ring
const DO_NOTHING_STEPS := 10      # a timed-out choice: the world just goes on
const Roadmap := preload("res://scenes/map/roadmap.gd")
const BEAT_START := 0.6           # seconds between one link showing and the next starting, at first
const BEAT_END := 0.3             # and once RAMP_LINKS consequences have shown: the chaos speeds up
const RAMP_LINKS := 12
const LINK_TIMEOUT := 12.0        # a link that has not shown by then stops holding up its chain
const MAX_LIVE := 6               # links playing at once, so cause and effect can still be followed
const HALF_VIEW := 250.0          # half the camera's width: a street spot is on screen inside this
## The few consequences that need their place to happen at all; every other one starts at the choice.
const AT_PLACE: Array[StringName] = [
	&"peck_late_rider",  # he has to be stopped at the red light as the bus comes
	&"peck_flock",       # clears the crumb pigeons, so not while they are still landing
	&"pull_fireworks",   # the finale over the final roof
]

## Choices: the label on the ring -> choice id.
const CHOICES := {"Peck": &"bag", "Wake": &"cat", "Pull": &"cart"}
## ROADMAP 1.1: the new choices, id -> label. They are keyed by id because two of them reuse "Peck";
## the street passes the id to chosen(), so a label only has to be unique on its own ring.
const LABELS := {
	&"fur_man": "Snatch", &"feeder": "Peck", &"girl": "Return", &"green": "Startle", &"busker": "Steal",
	&"doorbell": "Ring", &"boy": "Drop", &"junction": "Peck", &"valve": "Turn", &"roof_snow": "Knock"}
## Which ending each option feeds.
const SIDE := {
	&"bag": {&"act": &"apocalypse", &"leave": &"miracle"},
	&"cat": {&"act": &"apocalypse", &"leave": &"miracle"},
	&"cart": {&"act": &"miracle", &"leave": &"apocalypse"},
	# ROADMAP 2.1-2.10
	&"fur_man": {&"act": &"apocalypse", &"leave": &"miracle"},
	&"feeder": {&"act": &"apocalypse", &"leave": &"miracle"},
	&"girl": {&"act": &"miracle", &"leave": &"apocalypse"},
	&"green": {&"act": &"apocalypse", &"leave": &"miracle"},
	&"busker": {&"act": &"apocalypse", &"leave": &"miracle"},
	&"doorbell": {&"act": &"miracle", &"leave": &"apocalypse"},
	&"boy": {&"act": &"miracle", &"leave": &"apocalypse"},
	&"junction": {&"act": &"apocalypse", &"leave": &"miracle"},
	&"valve": {&"act": &"miracle", &"leave": &"apocalypse"},
	&"roof_snow": {&"act": &"apocalypse", &"leave": &"miracle"}}

## id: [choice, option, when, street x]. `when` is now, street, crossroad, chase or ending.
## An option's now and street entries are its chain, in the order written here: cause, then effect.
## A street x is the spot the link waits to see on screen; 0 plays wherever the camera is.
const LIST := {
	# bag, Peck
	&"peck_bell": [&"bag", &"act", &"now", 0.0],
	&"peck_crumbs": [&"bag", &"act", &"now", 0.0],
	&"peck_late_rider": [&"bag", &"act", &"crossroad", 0.0],
	&"peck_flock": [&"bag", &"act", &"chase", 0.0],
	&"peck_roof_pigeon": [&"bag", &"act", &"ending", 0.0],
	# bag, Leave
	&"bag_buys_balloon": [&"bag", &"leave", &"street", 900.0],
	&"bag_pizza_window": [&"bag", &"leave", &"street", 1300.0],
	&"bag_warm_window": [&"bag", &"leave", &"ending", 0.0],
	# cat, Wake
	&"wake_paint": [&"cat", &"act", &"now", 0.0],         # the bolting cat knocks the cans over
	&"wake_barking": [&"cat", &"act", &"street", 1000.0],  # the dog barks after it
	&"wake_dog_hides": [&"cat", &"act", &"now", 0.0],      # and cowers under the cart (its flag is set at the choice)
	&"wake_flowerpot": [&"cat", &"act", &"street", 1060.0], # the cat, up on the balcony, swats the pot down
	&"wake_glow_trail": [&"cat", &"act", &"street", 1150.0], # a villager slips in the paint and tracks it on
	&"wake_bus_skid": [&"cat", &"act", &"crossroad", 0.0],
	&"wake_blackout": [&"cat", &"act", &"chase", 0.0],
	&"wake_paw_roofs": [&"cat", &"act", &"chase", 0.0],
	&"wake_glowing_cat": [&"cat", &"act", &"ending", 0.0],
	# cat, Leave
	&"cat_petted_scarf": [&"cat", &"leave", &"street", 900.0],
	&"cat_mural_start": [&"cat", &"leave", &"street", 1000.0],
	&"cat_scarf_zebra": [&"cat", &"leave", &"crossroad", 0.0],
	&"cat_mural_done": [&"cat", &"leave", &"street", 1250.0],
	&"cat_on_chimney": [&"cat", &"leave", &"ending", 0.0],
	# cart, Pull
	&"pull_dog_chase": [&"cart", &"act", &"now", 0.0],
	&"pull_laundry": [&"cart", &"act", &"now", 0.0],
	&"pull_kids_balloons": [&"cart", &"act", &"street", 1100.0],
	&"pull_busker": [&"cart", &"act", &"street", 1200.0],
	&"pull_cart_rolls": [&"cart", &"act", &"street", 1250.0],
	&"pull_bus_stops": [&"cart", &"act", &"crossroad", 0.0],
	&"pull_festival": [&"cart", &"act", &"chase", 0.0],
	&"pull_cable_balloons": [&"cart", &"act", &"chase", 0.0],
	&"pull_fireworks": [&"cart", &"act", &"ending", 0.0],
	# cart, Leave
	&"cart_seller_walks": [&"cart", &"leave", &"street", 1150.0],
	&"cart_bus_runs_red": [&"cart", &"leave", &"crossroad", 0.0],
	&"cart_cable_short": [&"cart", &"leave", &"chase", 0.0],
	&"cart_dark_smoke": [&"cart", &"leave", &"ending", 0.0],
	# where the chains meet (added by _crossovers, never chosen directly)
	&"meet_balloon_pops": [&"", &"", &"now", 0.0],       # Wake then Pull: no dog to chase it
	&"meet_glow_art": [&"", &"", &"street", 1150.0],     # Pull then Wake: the crowd paints with the glow
	&"meet_two_balloons": [&"", &"", &"now", 0.0],       # Leave the bag then Pull: the rider's balloon too

	# ROADMAP 1.1: the roadmap's "early" (x < 700) and "corner" (x 1300-1900) moments are street
	# moments with an x; its "sewer" moment has its own queue, run by at_sewer().
	# ROADMAP 2.1 fur man, Snatch / Leave
	&"snatch_baguette": [&"fur_man", &"act", &"now", 0.0],
	&"snatch_crumb_trail": [&"fur_man", &"act", &"street", 600.0],
	&"snatch_decoys": [&"fur_man", &"act", &"chase", 0.0],
	&"fur_shares_bread": [&"fur_man", &"leave", &"street", 450.0],
	&"fur_feeds_birds": [&"fur_man", &"leave", &"ending", 0.0],
	# ROADMAP 2.2 bird feeder, Peck / Leave
	&"feeder_seed_spray": [&"feeder", &"act", &"now", 0.0],
	&"feeder_railing_flock": [&"feeder", &"act", &"street", 800.0],
	&"feeder_decoys": [&"feeder", &"act", &"chase", 0.0],
	&"feeder_top_up": [&"feeder", &"leave", &"street", 550.0],
	&"feeder_sparrows_sing": [&"feeder", &"leave", &"ending", 0.0],
	# ROADMAP 2.3 girl, Return / Leave
	&"return_mitten": [&"girl", &"act", &"now", 0.0],
	&"return_waves_rider": [&"girl", &"act", &"crossroad", 0.0],
	&"return_mitten_window": [&"girl", &"act", &"ending", 0.0],
	&"girl_cries": [&"girl", &"leave", &"street", 650.0],
	&"girl_dragged_red": [&"girl", &"leave", &"crossroad", 0.0],
	# ROADMAP 2.4 man in green, Startle / Leave
	&"startle_coffee": [&"green", &"act", &"now", 0.0],
	&"startle_ice_glaze": [&"green", &"act", &"street", 850.0],
	&"startle_bus_slides": [&"green", &"act", &"crossroad", 0.0],
	&"green_shares_coffee": [&"green", &"leave", &"street", 800.0],
	&"green_steaming_cups": [&"green", &"leave", &"ending", 0.0],
	# ROADMAP 2.5 busker coin case, Steal / Leave
	&"steal_coin": [&"busker", &"act", &"now", 0.0],
	&"steal_crowd_leaves": [&"busker", &"act", &"street", 1300.0],
	&"steal_bare_roofs": [&"busker", &"act", &"chase", 0.0],
	&"busker_flips_coin": [&"busker", &"leave", &"street", 1260.0],
	&"busker_song_roof": [&"busker", &"leave", &"ending", 0.0],
	# ROADMAP 2.6 doorbell, Ring / Leave. The doorbell comes after the bus has passed, so the
	# roadmap's "crossroad" consequence for Leave (bell_cuts_bus) has no bus left to cut in front of:
	# it needs a new place in the run before it can show.
	&"ring_door_early": [&"doorbell", &"act", &"now", 0.0],
	&"ring_cookie": [&"doorbell", &"act", &"street", 1900.0],
	&"ring_grandma_waves": [&"doorbell", &"act", &"ending", 0.0],
	&"bell_cold_wait": [&"doorbell", &"leave", &"now", 0.0],
	&"bell_cuts_bus": [&"doorbell", &"leave", &"crossroad", 0.0],
	# ROADMAP 2.7 boy, Drop / Leave
	&"drop_snow_laugh": [&"boy", &"act", &"now", 0.0],
	&"drop_snowball_fight": [&"boy", &"act", &"street", 1550.0],
	&"drop_roof_snowmen": [&"boy", &"act", &"chase", 0.0],
	&"drop_kids_wave": [&"boy", &"act", &"ending", 0.0],
	&"boy_pelts_bus": [&"boy", &"leave", &"crossroad", 0.0],
	&"boy_cracks_window": [&"boy", &"leave", &"chase", 0.0],
	&"boy_broken_window": [&"boy", &"leave", &"ending", 0.0],
	# ROADMAP 2.8 junction box, Peck / Leave
	&"box_sparks": [&"junction", &"act", &"now", 0.0],
	&"box_bus_barrels": [&"junction", &"act", &"crossroad", 0.0],
	&"box_lamps_fizz": [&"junction", &"act", &"chase", 0.0],
	&"box_lights_cycle": [&"junction", &"leave", &"now", 0.0],
	&"box_lights_twinkle": [&"junction", &"leave", &"ending", 0.0],
	# ROADMAP 2.9 sewer valve, Turn / Leave (chosen in the sewer, so its "sewer" beats are now)
	&"valve_groan": [&"valve", &"act", &"now", 0.0],
	&"valve_warm_steam": [&"valve", &"act", &"chase", 0.0],
	&"valve_people_dance": [&"valve", &"act", &"chase", 0.0],
	&"valve_steam_curls": [&"valve", &"act", &"ending", 0.0],
	&"valve_pressure": [&"valve", &"leave", &"now", 0.0],
	&"valve_pipe_burst": [&"valve", &"leave", &"chase", 0.0],
	&"valve_frozen_square": [&"valve", &"leave", &"ending", 0.0],
	# ROADMAP 2.10 roof snow ledge, Knock / Leave. Chosen mid chase, after at_chase() has run,
	# so the roadmap's "chase" beats are now.
	&"knock_snow_loose": [&"roof_snow", &"act", &"now", 0.0],
	&"knock_car_alarm": [&"roof_snow", &"act", &"now", 0.0],
	&"knock_alarms_wail": [&"roof_snow", &"act", &"ending", 0.0],
	&"roof_sled_ramp": [&"roof_snow", &"leave", &"now", 0.0],
	&"roof_sled_tracks": [&"roof_snow", &"leave", &"ending", 0.0],
	# ROADMAP 3: crossovers
	&"meet_swarm": [&"", &"", &"chase", 0.0],
	&"meet_dozens": [&"", &"", &"chase", 0.0],
	&"meet_anomaly": [&"", &"", &"street", 1000.0],
	&"meet_scarf_back": [&"", &"", &"street", 950.0],
	&"meet_warm_busker": [&"", &"", &"street", 1200.0],
	&"meet_ice_spin": [&"", &"", &"crossroad", 0.0],
	&"meet_blackout": [&"", &"", &"chase", 0.0],
	&"meet_steam_dance": [&"", &"", &"chase", 0.0],
	&"meet_scarf_snowman": [&"", &"", &"ending", 0.0],
	&"meet_snow_fort": [&"", &"", &"now", 0.0],
}
## Consequences of a crossover: id -> ending.
const MEET_SIDE := {&"meet_balloon_pops": &"apocalypse", &"meet_glow_art": &"miracle", &"meet_two_balloons": &"miracle",
	&"meet_swarm": &"apocalypse", &"meet_dozens": &"apocalypse", &"meet_anomaly": &"apocalypse",
	&"meet_scarf_back": &"miracle", &"meet_warm_busker": &"miracle", &"meet_ice_spin": &"apocalypse",
	&"meet_blackout": &"apocalypse", &"meet_steam_dance": &"miracle", &"meet_scarf_snowman": &"miracle",
	&"meet_snow_fort": &"miracle"}
## ROADMAP 3: crossovers that need two picks and nothing else. Each fires when the later of the two is made.
## meet_dozens (an "or") and meet_steam_dance (needs the crowd) are in _crossovers().
const MEETS := {
	&"meet_swarm": [[&"fur_man", &"act"], [&"bag", &"act"]],
	&"meet_anomaly": [[&"green", &"act"], [&"cat", &"act"]],
	&"meet_scarf_back": [[&"girl", &"act"], [&"cat", &"leave"]],
	&"meet_warm_busker": [[&"green", &"leave"], [&"cart", &"act"]],   # and the dog not hiding: _allowed()
	&"meet_ice_spin": [[&"green", &"act"], [&"cart", &"leave"]],
	&"meet_blackout": [[&"junction", &"act"], [&"cat", &"act"]],
	&"meet_scarf_snowman": [[&"boy", &"act"], [&"cat", &"leave"]],
	&"meet_snow_fort": [[&"roof_snow", &"act"], [&"boy", &"act"]],
}
## ROADMAP 1.7 / 5: consequences shown on one side before its escalation props appear.
const ESCALATE_AT: Array[int] = [10, 18]

var street: Node2D
var hud: Node
var picked := {}            # choice -> act / leave / timeout
var fired := {}             # consequence id -> true once it has started
var shown: Array[StringName] = []  # consequences in the order they appeared on screen
var _clock := 0.0
var _playing := {}          # links that have started but not yet shown: what MAX_LIVE counts
var _ended := {}            # consequence id -> true once its function has returned
var _later := {&"crossroad": [], &"sewer": [], &"chase": [], &"ending": []}
var reached := {}           # moment -> true once the run has got there (crossroad, sewer, chase, ending)
var _escalated := {}        # ROADMAP 1.7: "<side>_<threshold>" -> true once its props are placed
var _todo_said := {}        # ROADMAP: stubs that have printed their "todo" line

## Read by the street.
var dog_hiding := false     # the woken cat sent the dog under the cart
var crowd := false          # the busker has a crowd
var bus_mult := 1.0         # bus speed
var bus_shake := 1.0
var bus_delay := 0.0        # seconds the bus waits behind the late rider
var bus_skids := false
var bus_stops_for_dog := false

var _grandma: AnimatedSprite2D
var _line_shirts: Array[Sprite2D] = []
var _pigeons: Array[Sprite2D] = []
var _sheets: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ANIM + "sheets.json"))


func setup(owner_street: Node2D, frame_hud: Node) -> void:
	street = owner_street
	hud = frame_hud
	hud.destiny_steps = STEPS
	_always_there()


# ---------------------------------------------------------------- choosing and counting

## The street calls this when a choice closes. `outcome` is act, leave or timeout. The new choices
## pass their id as `choice_id`, since their labels repeat (ROADMAP 1.1). A conditional choice that is
## never offered never gets here, so it does not count as a timeout (ROADMAP 1.2).
func chosen(label: String, outcome: StringName, choice_id: StringName = &"") -> void:
	if choice_id == &"" and not CHOICES.has(label):
		return
	var choice: StringName = choice_id if choice_id != &"" else CHOICES[label]
	picked[choice] = outcome
	if outcome == &"timeout":
		hud.add_destiny(&"ordinary", float(DO_NOTHING_STEPS) / STEPS)
		Audio.sfx(&"destiny_ordinary")
		if Roadmap.VIGNETTES:
			call(StringName("_v_" + String(choice)))  # ROADMAP 1.6: a small Ordinary moment, no extra steps
		return
	if choice == &"cat" and outcome == &"act" and _allowed(&"wake_dog_hides"):
		dog_hiding = true  # judged at the choice, so a Pull made before the dog is seen hiding counts the same
	var links: Array[StringName] = []
	for id: StringName in LIST:
		var spec: Array = LIST[id]
		if spec[0] != choice or spec[1] != outcome or not _allowed(id):
			continue
		if id in AT_PLACE:
			_schedule(id)
		else:
			links.append(id)  # crossroad, chase and ending ones too: the whole effect starts at the choice
	_chain(links)
	_crossovers(choice, outcome)


func _allowed(id: StringName) -> bool:
	if dog_hiding and id in [&"pull_dog_chase", &"pull_busker", &"pull_bus_stops"]:
		return false  # the dog is hiding from the cat
	if crowd and id == &"wake_glow_trail":
		return false  # the crowd turns the paint into art instead
	if id == &"wake_dog_hides" and picked.get(&"cart") == &"act":
		return false  # the dog has already run off after the balloon
	# ROADMAP 3
	if id == &"pull_festival" and picked.get(&"busker") == &"act":
		return false  # the stolen coin stopped the music: no festival roofs
	if id == &"meet_warm_busker" and dog_hiding:
		return false
	return true


func _crossovers(choice: StringName, outcome: StringName) -> void:
	if choice == &"cart" and outcome == &"act" and dog_hiding:
		_schedule(&"meet_balloon_pops")
	if choice == &"cart" and outcome == &"act" and picked.get(&"bag") == &"leave":
		_schedule(&"meet_two_balloons")
	if choice == &"cat" and outcome == &"act" and crowd:
		_schedule(&"meet_glow_art")
	# ROADMAP 3: every pair includes a new choice, so none of these can fire until one is offered
	var now := [choice, outcome]
	for id: StringName in MEETS:
		var pair: Array = MEETS[id]
		if now in pair and picked.get(pair[0][0]) == pair[0][1] and picked.get(pair[1][0]) == pair[1][1] and _allowed(id):
			_schedule(id)
	var bread: bool = picked.get(&"fur_man") == &"act" or picked.get(&"bag") == &"act"
	if picked.get(&"feeder") == &"act" and bread and choice in [&"feeder", &"fur_man", &"bag"] and outcome == &"act":
		_schedule(&"meet_dozens")
	if choice == &"valve" and outcome == &"act" and crowd:
		_schedule(&"meet_steam_dance")


## A crossover, or anything else not chosen directly: its own one-link chain, or its place's queue.
func _schedule(id: StringName) -> void:
	if not id in AT_PLACE:
		_chain([id])
		return
	if reached.has(LIST[id][2]):  # that moment has been and gone: it will never show or count
		push_warning("dominoes: %s was chosen after the %s; it will not show" % [id, LIST[id][2]])
	_later[LIST[id][2]].append(id)


## Plays `links` one after another. Each starts once fewer than MAX_LIVE are playing, and the next waits
## until this one has shown (or its function has returned without showing, or LINK_TIMEOUT has passed),
## then a beat. A link whose street spot is still ahead of the camera is parked: it plays when the spot
## comes on screen, and the chain carries on without it.
func _chain(links: Array) -> void:
	for id: StringName in links:
		while _playing.size() >= MAX_LIVE:
			await street.ticked
		if not _on_screen(id):
			_park(id)
			continue
		_run(id)
		var give_up := _clock + LINK_TIMEOUT
		while not (id in shown or _ended.has(id)) and _clock < give_up:
			await street.ticked
		_playing.erase(id)  # timed out: it may still show later, but no longer holds a place
		await _wait(_beat())


## Waits for a parked link's spot to come on screen, then plays it.
func _park(id: StringName) -> void:
	while not _on_screen(id) or _playing.size() >= MAX_LIVE:
		await street.ticked
	_run(id)


## A link's street spot is on screen, or already behind the camera (it plays anyway, as before).
func _on_screen(id: StringName) -> bool:
	var x: float = LIST[id][3]
	return x == 0.0 or reached.has(&"chase") or x <= street.camera.get_screen_center_position().x + HALF_VIEW


## The pause before the next link: shorter the more the street has filled up.
func _beat() -> float:
	return lerpf(BEAT_START, BEAT_END, clampf(shown.size() / float(RAMP_LINKS), 0.0, 1.0))


## Plays a consequence; its function calls _count(id) at the moment it shows.
func _run(id: StringName) -> void:
	if fired.has(id):
		_ended[id] = true
		return
	fired[id] = true
	_playing[id] = true
	await call(StringName("_c_" + String(id)), id)
	_playing.erase(id)
	_ended[id] = true


## One step towards the consequence's ending, at the moment it is on screen.
func _count(id: StringName) -> void:
	var spec: Array = LIST[id]
	var ending: StringName = MEET_SIDE[id] if MEET_SIDE.has(id) else SIDE[spec[0]][spec[1]]
	hud.push_destiny(ending)
	shown.append(id)
	_playing.erase(id)


func _process(delta: float) -> void:
	_clock += delta


## The street calls these as the run reaches each place. Each returns once its consequences have begun.
func at_crossroad() -> void:
	reached[&"crossroad"] = true
	for id: StringName in _later[&"crossroad"]:
		_run(id)
	if bus_delay > 0.0:
		await _wait(bus_delay)


## The chase payoffs chain one after another over the rooftops. Street links still waiting play now.
func at_chase() -> void:
	reached[&"chase"] = true
	await _chain(_later[&"chase"].duplicate())
	if Roadmap.ESCALATION:
		_escalate()


## ROADMAP 1.1 / 6: the mouse sequence calls this once the mouse is in the sewer.
func at_sewer() -> void:
	reached[&"sewer"] = true
	_chain(_later[&"sewer"].duplicate())


func at_ending() -> void:
	reached[&"ending"] = true
	for id: StringName in _later[&"ending"]:
		_run(id)


# ---------------------------------------------------------------- ROADMAP 1.7 / 5: destiny escalation

## Counts the Apocalypse and Miracle consequences shown so far and places each side's props once it
## passes a threshold. The props add no ring steps.
func _escalate() -> void:
	for side: StringName in [&"apocalypse", &"miracle"]:
		var count := 0
		for id in shown:
			var spec: Array = LIST[id]
			if (MEET_SIDE[id] if MEET_SIDE.has(id) else SIDE[spec[0]][spec[1]]) == side:
				count += 1
		street.city_lights.escalate(side, count)
		for threshold in ESCALATE_AT:
			var key := "%s_%d" % [side, threshold]
			if count >= threshold and not _escalated.has(key):
				_escalated[key] = true
				call(StringName("_escalate_" + key), side)


## 10 consequences. Apocalypse: crack_crimson on walls, debris_floating over roofs.
## Also: the villagers react() here. Every other one turns and leaves, as react() describes.
func _escalate_apocalypse_10(side: StringName) -> void:
	_villagers_react(side)
	_todo(&"escalate_apocalypse_10")


## Each villager reacts once: react() multiplies their pace, so a second call would compound it, and
## whichever side passes 10 first sets their mood. Miracle drifts them towards the balloon cart.
func _villagers_react(side: StringName) -> void:
	var cart_x: float = street.get_node("Props/BalloonCart").position.x
	for i in street.npcs.size():
		var npc = street.npcs[i]
		if npc.mood == &"":
			npc.react(side, cart_x, i % 2 == 0)


## 18 consequences. Apocalypse: rift_crimson in the sky, lamp_bent_violet street lamps, window_eerie.
func _escalate_apocalypse_18(_side: StringName) -> void:
	_todo(&"escalate_apocalypse_18")


## 10 consequences. Miracle: confetti_snow falling, lantern_red on lines.
func _escalate_miracle_10(side: StringName) -> void:
	_villagers_react(side)
	_todo(&"escalate_miracle_10")


## 18 consequences. Miracle: festival_stall_small in the square, extra fairy_lights.
func _escalate_miracle_18(_side: StringName) -> void:
	_todo(&"escalate_miracle_18")


# ---------------------------------------------------------------- sheets and helpers

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


## Plays a sheet from assets/consequences on `sprite`. A loop repeats, a "once" sheet holds its last
## frame; a still or held sheet just shows frame `hold` and returns null.
func _sheet(sprite: Sprite2D, sheet: String, fps := 10.0, hold := 0) -> Tween:
	if sprite.has_meta(&"sheet"):
		(sprite.get_meta(&"sheet") as Tween).kill()
		sprite.remove_meta(&"sheet")
	var spec: Dictionary = _sheets[sheet]
	sprite.texture = load(ANIM + sheet + ".png")
	sprite.region_enabled = false
	sprite.hframes = int(spec.frames)
	sprite.vframes = 1
	sprite.frame = hold
	street.city_lights.keep_fx_bright(sprite, sheet)
	if spec.play in ["still", "held"]:
		return null
	var last := sprite.hframes - 1
	var play := sprite.create_tween()
	if spec.play == "loop":
		play.set_loops()
	play.tween_method(func(f: float): sprite.frame = mini(int(f), last), 0.0, float(sprite.hframes), sprite.hframes / fps)
	sprite.set_meta(&"sheet", play)
	return play


## Shows one frame of a sheet without playing it.
func _still(sprite: Sprite2D, sheet: String, frame := 0) -> void:
	if sprite.has_meta(&"sheet"):
		(sprite.get_meta(&"sheet") as Tween).kill()
		sprite.remove_meta(&"sheet")
	sprite.texture = load(ANIM + sheet + ".png")
	sprite.hframes = int(_sheets[sheet].frames)
	sprite.frame = frame
	street.city_lights.keep_fx_bright(sprite, sheet)


func _prop(file: String, at: Vector2, size := 0.5, fade := 0.4, parent: Node = null) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(file)
	sprite.position = at
	sprite.scale = Vector2.ONE * size
	(parent if parent else street.get_node("Props")).add_child(sprite)
	if fade > 0.0:
		sprite.modulate.a = 0.0
		sprite.create_tween().tween_property(sprite, "modulate:a", 1.0, fade)
	return sprite


## A sheet prop: a sprite playing (or holding) one of the brief's sheets, centred on `at`.
func _anim_prop(sheet: String, at: Vector2, size := 0.5, fps := 10.0, parent: Node = null, fade := 0.0) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.position = at
	sprite.scale = Vector2.ONE * size
	(parent if parent else street.get_node("Props")).add_child(sprite)
	_sheet(sprite, sheet, fps)
	if fade > 0.0:
		sprite.modulate.a = 0.0
		sprite.create_tween().tween_property(sprite, "modulate:a", 1.0, fade)
	return sprite


## A character whose animations come from the brief's sheets or a villager's walk ("npc:<name>").
## `at` is where their feet touch the ground; each sheet keeps its feet on that point.
func _actor(anims: Dictionary, at: Vector2, size := 0.5, fps := 10.0, start := "") -> AnimatedSprite2D:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var feet := {}
	for anim: String in anims:
		var src: String = anims[anim]
		frames.add_animation(anim)
		if src.begins_with("npc:"):
			var npc := src.substr(4)
			if anim == "idle":
				frames.add_frame(anim, load(NPC + npc + "_idle.png"))
			else:
				var walk: Texture2D = load(NPC + npc + "_walk.png")
				for i in int(walk.get_width() / 48):
					var cell := AtlasTexture.new()
					cell.atlas = walk
					cell.region = Rect2(i * 48, 0, 48, 64)
					frames.add_frame(anim, cell)
				frames.set_animation_speed(anim, 20.0)
			feet[anim] = Vector2(32, 59)
			continue
		var spec: Dictionary = _sheets[src]
		var tex: Texture2D = load(ANIM + src + ".png")
		for i in int(spec.frames):
			var cell := AtlasTexture.new()
			cell.atlas = tex
			cell.region = Rect2(i * spec.w, 0, spec.w, spec.h)
			frames.add_frame(anim, cell)
		frames.set_animation_speed(anim, fps)
		frames.set_animation_loop(anim, spec.play == "loop")
		feet[anim] = Vector2(spec.h / 2.0, 59.0 if spec.h == 64 else float(spec.h))
	var person := AnimatedSprite2D.new()
	person.sprite_frames = frames
	person.position = at
	person.scale = Vector2.ONE * size * PERSON_GROW
	person.animation_changed.connect(func():
		var f: Vector2 = feet.get(String(person.animation), Vector2(32, 59))
		person.offset = Vector2(0, f.x - f.y))
	street.get_node("Props").add_child(person)
	street.city_lights.add_actor(person)  # lamps light the side facing them
	person.play(start if start != "" else String(anims.keys()[0]))
	person.offset = Vector2(0, feet[String(person.animation)].x - feet[String(person.animation)].y)
	return person


## Plays a one-shot animation and waits for it to end.
func _once(person: AnimatedSprite2D, anim: String) -> void:
	person.play(anim)
	await person.animation_finished


## Walks (or trots) a character to `to` at `speed` px/s, playing its walk cycle if it has one.
func _walk(node: Node2D, to: Vector2, speed := 30.0, anim := "") -> void:
	if node is AnimatedSprite2D:
		node.flip_h = to.x < node.position.x
		if anim != "":
			node.play(anim)
		elif node.sprite_frames.has_animation("walk"):
			node.play("walk")
		elif node.sprite_frames.has_animation("run"):
			node.play("run")
	elif node is Sprite2D:
		node.flip_h = to.x < node.position.x
	var tween := node.create_tween()
	tween.tween_property(node, "position", to, maxf(node.position.distance_to(to) / speed, 0.05))
	await tween.finished
	if node is AnimatedSprite2D and node.sprite_frames.has_animation("idle"):
		node.play("idle")


## A jump along an arc: feet leave `from`, land on `to`.
func _leap(node: Node2D, to: Vector2, height: float, seconds: float) -> void:
	var from := node.position
	if node is Sprite2D or node is AnimatedSprite2D:
		node.flip_h = to.x < from.x
	var arc := node.create_tween()
	arc.tween_method(func(k: float): node.position = from.lerp(to, k) + Vector2(0, -height * 4.0 * k * (1.0 - k)), 0.0, 1.0, seconds)
	await arc.finished


## Falls straight down under gravity from where it is to `floor_y`.
func _drop(node: Node2D, floor_y: float, drift := 0.0) -> void:
	var fall := node.create_tween().set_parallel()
	var seconds := sqrt(maxf(floor_y - node.position.y, 1.0) / 300.0)  # g of about 600 px/s^2
	fall.tween_property(node, "position:y", floor_y, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(node, "position:x", node.position.x + drift, seconds)
	await fall.finished


func _hop(node: Node2D, height := 4.0, times := 1) -> void:
	var base := node.position.y
	var tween := node.create_tween()
	for i in times:
		tween.tween_property(node, "position:y", base - height, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(node, "position:y", base, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tween.finished


## A burst of white, yellow and violet sparks (spark_burst), gone once it has played.
func _sparks(at: Vector2, _colour := Color.WHITE, _amount := 0) -> void:
	var burst := _anim_prop("spark_burst", at, 0.6, 16.0, street)
	burst.z_index = 12
	await _wait(0.6)
	burst.queue_free()


## True when the hanging string of the half-size balloon (head above its position, string below) passes `point`.
func _string_touches(balloon: Sprite2D, point: Vector2) -> bool:
	return absf(balloon.position.x - point.x) < 4.0 and point.y > balloon.position.y - 2.0 and point.y < balloon.position.y + 10.0


func _building(node_name: String) -> Sprite2D:
	return street.get_node("Buildings/wc_" + node_name)


## World y of the top of a building's roof (first solid pixel) at world x.
func _roof_y(building: Sprite2D, world_x: float) -> float:
	var image := building.texture.get_image()
	var x := clampi(int(world_x - building.position.x), 0, image.get_width() - 1)
	for y in image.get_height():
		if image.get_pixel(x, y).a > 0.8:
			return building.position.y + y
	return building.position.y


## "_lights" fades the building's extra window-glow layer in on top; "_unlit" swaps to its dark-window art.
## (The _lights files hold only the glow, not a whole building.)
func _relight(building: Sprite2D, variant: String) -> void:
	var path: String = building.get_meta(&"art", building.texture.resource_path)
	if path == "":
		return
	building.set_meta(&"art", path)
	var stem := path.get_basename()
	var glow := building.get_node_or_null("Glow") as Sprite2D
	if variant == "_lights":
		if glow:
			return
		glow = Sprite2D.new()
		glow.name = "Glow"
		glow.texture = load(stem + "_lights.png")
		glow.centered = false
		glow.material = street.city_lights.bright  # windows stay bright at dusk
		glow.modulate.a = 0.0
		building.add_child(glow)
		glow.create_tween().tween_property(glow, "modulate:a", 1.0, 0.6)
	else:
		if glow:
			glow.queue_free()
		var dark: Texture2D = load(stem + "_unlit.png")
		if dark:
			building.texture = dark


## The buildings past the side street, where the pigeon chase and the endings play.
func _east_buildings() -> Array[Sprite2D]:
	var list: Array[Sprite2D] = []
	for node in street.get_node("Buildings").get_children():
		if node is Sprite2D and node.position.x > 2000.0 and node.texture and "/buildings/" in node.get_meta(&"art", node.texture.resource_path):
			list.append(node)
	return list


func _lamps(from_x: float) -> Array[Sprite2D]:
	var lamps: Array[Sprite2D] = []
	for node in street.get_node("Props").get_children():
		if node is Sprite2D and node.texture and node.get_meta(&"lamp", node.texture.resource_path.ends_with("street_lamp.png")) and node.position.x > from_x:
			node.set_meta(&"lamp", true)
			lamps.append(node)
	lamps.sort_custom(func(a: Sprite2D, b: Sprite2D): return a.position.x < b.position.x)
	return lamps


## A lamp flickers (lamp_flicker: on, dim, off, on). `off` leaves it dark.
func _flicker(lamp: Sprite2D, seconds: float, off: bool) -> void:
	if not off and lamp.has_meta(&"blackout"):
		return
	if off:
		lamp.set_meta(&"blackout", true)
	var flicker := _sheet(lamp, "lamp_flicker", 12.0)
	await _wait(seconds)
	if lamp.get_meta(&"sheet", null) != flicker:
		return
	if off:
		_still(lamp, "lamp_flicker", 2)
	else:
		flicker.kill()
		lamp.remove_meta(&"sheet")
		lamp.texture = load("res://assets/city/props/street_lamp.png")
		lamp.hframes = 1
		lamp.frame = 0


func _camera_left() -> float:
	return street.camera.get_screen_center_position().x - 250.0


# ---------------------------------------------------------------- people and things that are always there

## The alley's fire-escape ladder (x) and the cafe's balcony next to it, where the pot stands.
const LADDER_X := 1076.0
const LADDER_FOOT := 168.0
const CAFE_RAIL := Vector2(1138, 119)   # where the cat stands on the balcony railing
const POT_AT := Vector2(1155, 115)
const CAFE_ROOF := Vector2(1150, 46)
## Grandma's balcony on the narrow burgundy house: the floor, and the railing drawn over her.
const BALCONY := Vector2(971, 134)
const RAILING := Rect2(25, 90, 36, 12)   # in the burgundy house's own pixels
const LINE_AT := Vector2(954, 112)       # top-left of the washing line, standing on the railing
const LINE_SIZE := 0.75
const SHIRT_X: Array[float] = [10.0, 23.0, 36.0]   # shirt centres along the line, in line pixels
const SHIRT_TINT: Array[Color] = [Color(1, 1, 1), Color(0.6, 0.75, 1.0), Color(1.0, 0.55, 0.5)]
const SELLER_AT := Vector2(1104, 222)
const ALLEY_MURAL := Vector2(1023, 98)   # centre of the mural on the alley's back wall
const ALLEY_CRATES := Vector2(1058, 133) # top of the crate stack the artist stands on
const PIZZA_WINDOW := Vector2(1313, 115)
const FINAL_WINDOW := Vector2(3232, 88)
const FINAL_CHIMNEY := Vector2(3290, 38)
const BUSKER_AT := Vector2(1212, 224)

var _pot: Sprite2D
var _seller: AnimatedSprite2D
var _cat_on_rail := false


func _always_there() -> void:
	_pot = _anim_prop("flowerpot_fall", POT_AT, 0.5)
	_still(_pot, "flowerpot_fall", 0)
	_seller = _actor({"idle": "seller_idle_with_bunch", "offer": "seller_offer_balloon", "run": "seller_run_after_dog",
		"walk": "seller_walk_with_bunch"}, SELLER_AT, 0.5)
	_seller.flip_h = true  # facing his cart
	_laundry_idle()


## She is always on her balcony pegging shirts out, unless a balloon takes one.
func _laundry_idle() -> void:
	var props := street.get_node("Props")
	_grandma = _actor({"idle": "grandma_hang_laundry", "shocked": "grandma_shocked", "reach": "grandma_reach",
		"give_up": "grandma_give_up"}, BALCONY, 0.5)
	var house := _building("house_narrow_burgundy")
	var railing := Sprite2D.new()  # the balcony railing, drawn again over her legs
	railing.texture = house.texture
	railing.region_enabled = true
	railing.region_rect = RAILING
	railing.centered = false
	railing.position = house.position + RAILING.position
	props.add_child(railing)
	var line := Sprite2D.new()  # the line and its posts; the shirts on it are separate so they can flutter
	line.texture = _empty_line()
	line.centered = false
	line.scale = Vector2.ONE * LINE_SIZE
	line.position = LINE_AT
	props.add_child(line)
	for i in 3:
		var shirt := Sprite2D.new()
		shirt.centered = false
		shirt.scale = Vector2.ONE * LINE_SIZE
		shirt.modulate = SHIRT_TINT[i]
		shirt.position = LINE_AT + Vector2(SHIRT_X[i] - 7.5, 4.0) * LINE_SIZE
		props.add_child(shirt)
		_sheet(shirt, "shirt_flutter", 6.0 + i)
		_line_shirts.append(shirt)
	var basket := Sprite2D.new()
	basket.centered = false
	basket.scale = Vector2.ONE * LINE_SIZE
	basket.position = BALCONY + Vector2(-17, -12)
	props.add_child(basket)
	_still(basket, "laundry_basket")


## laundry_line with its three shirts taken off, so the shirts can be animated one by one.
func _empty_line() -> Texture2D:
	var image: Image = (load(ANIM + "laundry_line.png") as Texture2D).get_image()
	image.decompress()
	for y in [3, 4] + range(6, image.get_height()):
		for x in range(3, image.get_width() - 3):
			image.set_pixel(x, y, Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(image)


## The middle shirt's peg point, where the escaping balloon's string catches.
func _shirt_point() -> Vector2:
	return LINE_AT + Vector2(SHIRT_X[1], 8.0) * LINE_SIZE


# ---------------------------------------------------------------- the cat: run, climb, swat

## Switches the street cat to the brief's 32 px sheets (cat_bolt, cat_climb, cat_knock_pot).
## Its position is then 8 px above its paws.
func cat_small(cat: Sprite2D) -> void:
	if street.cat_anim:
		street.cat_anim.kill()
	cat.show()
	cat.modulate = Color.WHITE
	cat.rotation = 0.0
	cat.scale = Vector2.ONE * 0.5
	cat.position.y = street.GROUND - 8.0
	_cat_run(cat)


func _cat_run(cat: Sprite2D) -> void:
	cat.offset = Vector2(0, 5)  # cat_bolt's paws sit 5 px above the bottom of its cell
	_sheet(cat, "cat_bolt", 12.0)


func _cat_climb(cat: Sprite2D) -> void:
	cat.offset = Vector2.ZERO
	_sheet(cat, "cat_climb", 12.0)


## Woken and paint-pawed, the cat bolts down the street to the alley, runs up its fire-escape ladder
## and steps onto the cafe's balcony railing beside the flowerpot. It waits there for the crow.
func cat_flees(cat: Sprite2D) -> void:
	_cat_run(cat)
	_paw_trail(cat)
	await _walk(cat, Vector2(LADDER_X - 6.0, street.GROUND - 8.0), 95.0)
	_cat_climb(cat)
	await _leap(cat, Vector2(LADDER_X, LADDER_FOOT - 8.0), 10.0, 0.3)
	var up := cat.create_tween()
	up.tween_property(cat, "position:y", CAFE_RAIL.y - 14.0, (LADDER_FOOT - CAFE_RAIL.y) / 40.0)
	await up.finished
	await _leap(cat, CAFE_RAIL - Vector2(0, 8), 8.0, 0.3)
	cat.flip_h = false
	cat.offset = Vector2.ZERO
	_still(cat, "cat_knock_pot", 0)
	_cat_on_rail = true


## The cat swats the pot off the balcony. It falls straight down onto the pavement, a hazard for a low
## crow, and the cat climbs on to the roof and away over the rooftops.
func _c_wake_flowerpot(id: StringName) -> void:
	var cat: Sprite2D = street.cat
	while not _cat_on_rail:
		await street.ticked
	await _wait(0.3)
	await _sheet(cat, "cat_knock_pot", 12.0).finished
	_sheet(_pot, "flowerpot_fall", 12.0)
	await _drop(_pot, street.GROUND - 5.0, 3.0)
	Audio.sfx(&"glass_shatter")  # PLACEHOLDER smash
	_sheet(_pot, "flowerpot_smash", 12.0)
	_count(id)
	if absf(street._crow_centre().x - _pot.position.x) < 14.0 and street._crow_centre().y > street.GROUND - 30.0:
		street.stun()
	_cat_exit(cat)


## Paint on its paws: glowing prints behind the bolting cat, from the cans to the alley ladder.
func _paw_trail(cat: Sprite2D) -> void:
	var last := cat.position.x
	while cat.position.x < LADDER_X - 8.0:
		if cat.position.x - last >= 12.0:
			last = cat.position.x
			_anim_prop("glow_pawprints", Vector2(last - 6.0, street.GROUND), 0.5, 10.0, street.get_node("Ground"))
		await street.ticked


## The cat climbs to the cafe roof and runs off along the roof line, out of the right edge of the view.
func _cat_exit(cat: Sprite2D) -> void:
	_cat_climb(cat)
	var up := cat.create_tween()
	up.tween_property(cat, "position", CAFE_ROOF - Vector2(0, 8), 1.2)
	await up.finished
	_cat_run(cat)
	cat.flip_h = false
	var feet := cat.position.y + 8.0
	while cat.position.x < minf(street.camera.get_screen_center_position().x + 260.0, street.RIGHT):
		var dt := street.get_process_delta_time()
		var x := cat.position.x + 80.0 * dt
		var roof := _roof_at(x, street.GROUND)
		if absf(roof - feet) <= 6.0:  # the same roof, its pitch or its snow: run along it
			feet = move_toward(feet, roof, 120.0 * dt)
			cat.position = Vector2(x, feet - 8.0)
		else:  # a chimney, an edge, a gap or a step: leap to the next roof
			var land := _landing(x, feet)
			var top := minf(feet, land.y)  # the arc clears whatever it passes over, a chimney or a higher roof
			for over in range(int(x), int(land.x), 2):
				top = minf(top, _roof_at(over, street.GROUND))
			await _leap(cat, land - Vector2(0, 8), 6.0 + (feet + land.y) / 2.0 - top, 0.35)
			feet = land.y
		await street.ticked
	cat.hide()


## Where the leaping cat lands: the first steady roof within a jump at its own height (over a chimney),
## else up or down a storey, else what is right ahead.
func _landing(x: float, feet: float) -> Vector2:
	for reach in [8.0, 40.0]:
		for dx in range(4, 64, 2):
			var near := _roof_at(x + dx, street.GROUND)
			var on := _roof_at(x + dx + 4.0, street.GROUND)
			if absf(near - feet) < reach and absf(on - near) <= 3.0:
				return Vector2(x + dx + 4.0, on)
	return Vector2(x + 8.0, _roof_at(x + 8.0, street.GROUND))


var _roof_images := {}  # building -> Image, so the roof line is read from the art once


## The roof line under world x: the highest roof of the buildings covering x, or `fallback` where there are none.
func _roof_at(x: float, fallback: float) -> float:
	var best := INF
	for node in street.get_node("Buildings").get_children():
		if not (node is Sprite2D and node.texture and "/buildings/" in node.get_meta(&"art", node.texture.resource_path)):
			continue
		var local := int(x - node.position.x)
		if local < 0 or local >= node.texture.get_width():
			continue
		if not _roof_images.has(node):
			_roof_images[node] = node.texture.get_image()
		var image: Image = _roof_images[node]
		for y in image.get_height():
			if image.get_pixel(local, y).a > 0.8:
				best = minf(best, node.position.y + y)
				break
	return fallback if best == INF else best


# ---------------------------------------------------------------- bag, Peck (Apocalypse)

## The rider thumbs his bell in a panic; the sleeping cat's ears twitch and one eye opens.
func _c_peck_bell(id: StringName) -> void:
	await street.bag_pecked  # the first beak strike on the bag
	street.rider_once("rider_ring_bell")
	Audio.sfx(&"ui_choice_open")  # PLACEHOLDER bicycle bell
	_count(id)
	var cat: Sprite2D = street.cat
	if street.cat_anim:
		street.cat_anim.kill()
	cat.scale = Vector2.ONE * 0.5
	cat.offset = Vector2.ZERO
	cat.position.y = street.GROUND - 8.0
	await _sheet(cat, "cat_ears_twitch", 6.0).finished
	await _wait(0.6)
	cat.scale = Vector2.ONE * street.CAT_SCALE
	cat.position.y = street.GROUND - street.CAT_FEET * street.CAT_SCALE
	street._cat_play("cat_sleep", 6.0, true)


## The second peck's jolt (or the brake, if that comes first) throws the pizza box off the bag: it leaves
## the rider's sheet closed, tumbles to the kerb, bursts open, and pigeons glide down to the crumbs.
func _c_peck_crumbs(id: StringName) -> void:
	while street.bag_pecks < 2:
		await street.ticked
	street.take_pizza_out()
	await street.rider_once("rider_pizza_box_falls")
	var biker: AnimatedSprite2D = street.biker
	var box := _prop(DETAILS + "pizza_box.png", biker.position + Vector2(-23, -15) * biker.scale.x / 0.6, 0.4, 0.0)
	box.rotation = -0.6  # as the sheet's last frame leaves it, behind the bag
	box.create_tween().tween_property(box, "rotation", 0.3, 0.35)
	await _drop(box, street.GROUND - 6.0, -6.0)
	box.rotation = 0.0
	_still(box, "pizza_box_open")
	street._puff(box.position + Vector2(0, 4))
	var crumbs := _anim_prop("crumbs", box.position + Vector2(9, 5), 0.5, 10.0, street.get_node("Ground"))
	_count(id)
	await _wait(1.5)
	const BEAK := 7.0  # pigeon_peck_ground's beak, ahead of its feet at 0.6
	for i in 3:
		var from_left := i != 1
		var bird := _pigeon(Vector2(crumbs.position.x + (-140.0 - i * 30.0 if from_left else 140.0), 40.0 + i * 12.0))
		var land := Vector2(crumbs.position.x + (-BEAK - 1.0 + i * 1.5 if from_left else BEAK), street.GROUND - 1.0)
		_glide_and_peck(bird, land, 1.4 + i * 0.3)
		_pigeons.append(bird)


## A pigeon sprite whose position is its feet.
func _pigeon(at: Vector2) -> Sprite2D:
	var bird := Sprite2D.new()
	bird.centered = false
	bird.offset = Vector2(-16, -28)
	bird.scale = Vector2.ONE * 0.6
	bird.position = at
	street.get_node("Props").add_child(bird)
	_sheet(bird, "pigeon_fly", 12.0)
	return bird


## Glides down (pigeon_fly), touches down (pigeon_land) and pecks at the crumbs or looks around.
func _glide_and_peck(bird: Sprite2D, land: Vector2, seconds: float, perch := false) -> void:
	bird.flip_h = land.x < bird.position.x
	_sheet(bird, "pigeon_fly", 12.0)
	var glide := bird.create_tween()
	glide.tween_property(bird, "position", land, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await _wait(maxf(seconds - 0.5, 0.0))
	await _sheet(bird, "pigeon_land", 12.0).finished
	_sheet(bird, "pigeon_perched_idle" if perch else "pigeon_peck_ground", 6.0 if perch else 8.0)


## Late after the jolts, the rider pedals flat out across the junction on amber; the bus has to wait for him.
func _c_peck_late_rider(id: StringName) -> void:
	bus_delay = 2.2
	var late: AnimatedSprite2D = street.biker  # the same rider, who dawdled behind after the pecks
	late.position.x = maxf(late.position.x, _camera_left() - 40.0)  # left far behind: start him just off screen
	late.play("rider_pedal_hard")
	street.ride_to = street.RIGHT + 200.0  # past the camera limit
	street.ride_speed = street.RIDE_SPEED
	_count(id)
	await _wait(0.6)
	Audio.sfx(&"bus_horn")


## The crumb flock takes off after the thief and settles on the ridges of the square.
func _c_peck_flock(id: StringName) -> void:
	for bird in _pigeons:
		bird.queue_free()  # they left the crumbs long ago, far behind
	_pigeons.clear()
	var roofs := _east_buildings()
	for i in mini(3, roofs.size()):
		var house := roofs[i]
		var x := house.position.x + 24.0 + i * 14.0
		var bird := _pigeon(Vector2(_camera_left() - 20.0, 200.0 - i * 10.0))
		_sheet(bird, "pigeon_takeoff", 12.0)
		_glide_and_peck(bird, Vector2(x, _roof_y(house, x)), 2.0 + i * 0.4, true)
		_pigeons.append(bird)
	_count(id)


func _c_peck_roof_pigeon(id: StringName) -> void:
	var house := _building("house_brick_end")
	var x: float = street.PIGEON_PERCHES[-1].x + 22.0
	var bird := _pigeon(Vector2(x + 120.0, 0.0))
	_glide_and_peck(bird, Vector2(x, _roof_y(house, x)), 1.6, true)
	_count(id)


# ---------------------------------------------------------------- bag, Leave (Miracle)

## The pizza arrives on time: the pizzeria's upstairs lights come on and a parent and kid wave from the window.
func _c_bag_pizza_window(id: StringName) -> void:
	_relight(_building("pizza"), "_lights")
	_anim_prop("family_window_wave", PIZZA_WINDOW, 0.62, 6.0, null, 0.6)
	_count(id)


## The rider stops at the cart, pays, takes a balloon from the seller and ties it to his bag.
func _c_bag_buys_balloon(id: StringName) -> void:
	var cart: Sprite2D = street.get_node("Props/BalloonCart")
	while street.biker.position.x < cart.position.x + 40.0:
		await street.ticked
	var keep_to: float = street.ride_to
	street.ride_to = street.biker.position.x  # he stops beside the seller
	_seller.flip_h = true
	_seller.play("offer")
	await street.rider_once("rider_buy_balloon")
	_seller.play("idle")
	street.set_rider_balloon(true)
	street.ride_to = keep_to
	street._bike("13_cycling_normal")
	_count(id)


func _c_bag_warm_window(id: StringName) -> void:
	_relight(_building("house_brick_end"), "_lights")
	_anim_prop("family_window_wave", FINAL_WINDOW, 0.62, 6.0, null, 0.6)
	_count(id)


# ---------------------------------------------------------------- cat, Wake (Apocalypse)

func _c_wake_paint(id: StringName) -> void:
	while not street.get_node("PaintSplatter").visible:
		await street.ticked
	_count(id)


func _c_wake_barking(id: StringName) -> void:
	for i in 3:  # PLACEHOLDER: one bark sound, louder each time, moving down the street ahead
		Audio.volume(&"dog_bark", 0.3 + i * 0.3)
		Audio.sfx(&"dog_bark")
		if i == 1:
			_count(id)
		await _wait(0.7)
	Audio.volume(&"dog_bark", 1.0)


## A villager walks into the spilled paint, slips on it, and then leaves glowing prints all the way to the crossroad.
func _c_wake_glow_trail(id: StringName) -> void:
	var walker := _actor({"walk": "npc:man_fur", "idle": "npc:man_fur", "slip": "villager_slip", "glow": "villager_glow_walk"},
		Vector2(_camera_left() - 20.0, street.GROUND), 0.5)
	await _walk(walker, Vector2(838, street.GROUND), 34.0)
	await _once(walker, "slip")
	_count(id)
	walker.flip_h = false
	walker.play("glow")
	var x := 838.0
	var left := true
	while x < street.CURB_X - 30.0:
		var step := x + 11.0
		var move := walker.create_tween()
		move.tween_property(walker, "position:x", step, 11.0 / 34.0)
		await move.finished
		x = step
		var print_ := _anim_prop("glow_footprint", Vector2(x - 4.0, street.GROUND + (1.0 if left else -1.0)), 0.5, 10.0, street.get_node("Ground"))
		print_.modulate.a = clampf(1.0 - (x - 838.0) / 1400.0, 0.35, 1.0)  # the paint wears off
		left = not left
	walker.queue_free()


## The cat's dash past the cart sends the dog to cower under it. The flag is set at the Wake choice, so a
## Pull made before the dog is seen hiding is judged the same as one made after.
func _c_wake_dog_hides(id: StringName) -> void:
	dog_hiding = true
	var dog: AnimatedSprite2D = street.get_node("Props/Dog")
	var cart: Sprite2D = street.get_node("Props/BalloonCart")
	while street.cat.position.x < dog.position.x:  # the bolting cat reaches the dog
		await street.ticked
	dog.get_parent().move_child(dog, cart.get_index())  # drawn behind the cart
	await _walk(dog, Vector2(cart.position.x + 22.0, 212.0), 90.0)
	dog.flip_h = true
	dog.play("hide")
	_count(id)


func _c_wake_bus_skid(id: StringName) -> void:
	bus_skids = true
	bus_mult = 1.15
	bus_shake = 2.0
	_count(id)  # the skid, its glowing tyre marks and the snapped line play in the street's bus pass


## The cut power line takes the street lights down one by one, then the windows, and the sky reddens.
func _c_wake_blackout(id: StringName) -> void:
	for lamp in _lamps(2030.0):
		_sparks(lamp.position + Vector2(32, 8))
		_flicker(lamp, 0.6, true)
		await _wait(0.35)
	for building in _east_buildings():
		_relight(building, "_unlit")
		await _wait(0.15)
	var sky: Node = street.get_node("SkyLayer").get_child(0)
	sky.create_tween().tween_property(sky, "modulate", Color(1.3, 0.6, 0.55), 3.0)
	street.city_lights.set_mood(&"apocalypse")  # the lamps still lit burn red and flicker
	_count(id)


## The cat's glowing prints run along the ridges, the way it fled across the roofs.
func _c_wake_paw_roofs(id: StringName) -> void:
	for house in _east_buildings():
		for k in 3:
			var x := house.position.x + 24.0 + k * 22.0
			_anim_prop("glow_pawprints", Vector2(x, _roof_y(house, x) + 2.0), 0.6, 10.0, null, 0.6)
	_count(id)


func _c_wake_glowing_cat(id: StringName) -> void:
	var house := _building("apartment")
	var x := house.position.x + 83.0
	_anim_prop("cat_glow_sit", Vector2(x, _roof_y(house, x) - 8.0), 0.5, 5.0, null, 0.6)
	_count(id)


# ---------------------------------------------------------------- cat, Leave (Miracle)

## A passer-by crouches to pet the sleeping cat; her red scarf slides off onto the pavement.
func _c_cat_petted_scarf(id: StringName) -> void:
	var passer := _actor({"walk": "npc:woman_blue", "idle": "npc:woman_blue", "pet": "passerby_pet_cat"},
		Vector2(_camera_left() - 20.0, street.GROUND), 0.5)
	await _walk(passer, Vector2(street.cat.position.x - 12.0, street.GROUND), 25.0)
	passer.flip_h = false
	await _once(passer, "pet")
	await _wait(0.8)
	var scarf := _anim_prop("scarf_blow", passer.position + Vector2(6, -3), 0.5)
	_still(scarf, "scarf_blow", 0)
	_count(id)
	await _walk(passer, Vector2(_camera_left() - 40.0, street.GROUND), 25.0)
	passer.queue_free()
	_dropped_scarf = scarf


var _dropped_scarf: Sprite2D


## The artist comes back for the paint cans and carries them off to the alley wall, where they paint a mural.
func _c_cat_mural_start(id: StringName) -> void:
	var artist := _actor({"walk": "artist_walk", "paint": "artist_paint_wall"}, Vector2(_camera_left() - 20.0, street.GROUND), 0.5)
	await _walk(artist, Vector2(street.get_node("PaintCans").position.x - 10.0, street.GROUND), 32.0)
	artist.stop()
	await _hop(artist, 2.0)  # picks up the cans
	street.get_node("PaintCans").hide()
	_count(id)
	await _walk(artist, Vector2(ALLEY_CRATES.x + 22.0, street.GROUND), 40.0)
	await _leap(artist, ALLEY_CRATES, 26.0, 0.5)  # up onto the crate stack
	artist.flip_h = true  # facing the wall
	artist.play("paint")
	_mural = _anim_prop("mural_stages", ALLEY_MURAL, 0.5, 1.0, street.get_node("Buildings"), 1.0)
	for stage in 3:
		if _mural.frame >= 3:
			break
		_mural.frame = stage
		await _wait(4.0)


var _mural: Sprite2D


## The scarf blows down the street and across the zebra crossing.
func _c_cat_scarf_zebra(id: StringName) -> void:
	var from := Vector2(_camera_left() - 10.0, street.GROUND - 3.0)
	if is_instance_valid(_dropped_scarf):
		_dropped_scarf.queue_free()  # the wind has taken it down the street
	var scarf := _anim_prop("scarf_blow", from, 0.5, 10.0)
	var blow := scarf.create_tween()
	blow.tween_property(scarf, "position", Vector2(street.LANE_X - 30.0, street.GROUND + 8.0), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await blow.finished
	_count(id)


## The alley mural is finished: a glowing crow holding a walnut.
func _c_cat_mural_done(id: StringName) -> void:
	if not is_instance_valid(_mural):
		_mural = _anim_prop("mural_stages", ALLEY_MURAL, 0.5, 1.0, street.get_node("Buildings"), 1.0)
	_mural.frame = 3
	_count(id)


func _c_cat_on_chimney(id: StringName) -> void:
	_anim_prop("cat_sleep_chimney", FINAL_CHIMNEY + Vector2(12, 3), 0.5, 3.0, null, 0.6)
	_count(id)


# ---------------------------------------------------------------- cart, Pull (Miracle)

## The dog chases the balloon, and the seller runs after his dog.
func _c_pull_dog_chase(id: StringName) -> void:
	var dog: AnimatedSprite2D = street.get_node("Props/Dog")
	while dog.animation != &"run" and dog.animation != &"jump":
		await street.ticked
	_count(id)
	await _walk(_seller, Vector2(_camera_left() - 60.0, street.GROUND), 70.0, "run")
	_seller.hide()


## The escaping balloon's string catches a shirt off grandma's line and carries it away; she jolts,
## reaches after it, shakes her fist and finally waves it off.
func _c_pull_laundry(id: StringName) -> void:
	var balloon: Sprite2D = street.get_node("Props/Balloon")
	while not balloon.visible:
		await street.ticked
	var point := _shirt_point()
	while balloon.visible and not _string_touches(balloon, point):
		await street.ticked
	if not balloon.visible or dog_hiding:
		return  # with the dog hiding the balloon pops here instead; that is meet_balloon_pops
	_count(id)
	var shirt := _line_shirts[1]
	shirt.reparent(balloon, false)  # snagged on the string, twisting as it rises
	shirt.scale = Vector2.ONE * 1.2   # 0.6 on screen, inside the half-size balloon
	shirt.position = Vector2(-8, 2)
	_sheet(shirt, "shirt_carried", 8.0)
	await _once(_grandma, "shocked")
	_grandma.play("reach")
	while balloon.visible:
		await street.ticked
	await _once(_grandma, "give_up")
	_grandma.play("idle")


## Two kids slip out of the alley to the abandoned cart: one jumps for a balloon and walks off with it,
## the other cheers as the rest float away.
func _c_pull_kids_balloons(id: StringName) -> void:
	var cart: Sprite2D = street.get_node("Props/BalloonCart")
	var bunch := cart.position + Vector2(52, 6)  # the balloons tied on the cart
	var grabber := _actor({"jump": "kid_jump_grab_balloon", "walk": "kid_walk_with_balloon"}, Vector2(bunch.x - 6.0, street.GROUND), 0.5, 10.0)
	var fan := _actor({"cheer": "kid_cheer"}, Vector2(cart.position.x - 14.0, street.GROUND), 0.5, 8.0)
	for kid in [grabber, fan]:
		kid.modulate.a = 0.0
		kid.create_tween().tween_property(kid, "modulate:a", 1.0, 0.4)
	await _once(grabber, "jump")
	_count(id)
	for i in 3:
		var balloon := _prop(DESTINY + "balloon_single.png", bunch + Vector2(-6 + i * 6, 0), 0.5, 0.0)
		balloon.modulate = Color.from_hsv(randf(), 0.45, 1.0)
		var rise := balloon.create_tween()
		rise.tween_interval(0.3 + i * 0.4)
		rise.tween_property(balloon, "position", balloon.position + Vector2(randf_range(-50, 30), -260), 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		rise.tween_callback(balloon.queue_free)
	await _walk(grabber, Vector2(_camera_left() - 30.0, street.GROUND), 30.0)
	grabber.queue_free()


## A busker sets up by the bakery and plays; people stop to clap and cheer.
func _c_pull_busker(id: StringName) -> void:
	crowd = true
	var busker := _actor({"play": "busker_play_guitar"}, BUSKER_AT, 0.5, 8.0)
	busker.modulate.a = 0.0
	busker.create_tween().tween_property(busker, "modulate:a", 1.0, 0.8)
	_count(id)
	var who := [["man_green", "clap", "watcher_clap"], ["girl_winter", "cheer", "watcher_cheer"]]
	for i in 2:
		var watcher := _actor({"walk": "npc:" + who[i][0], "idle": "npc:" + who[i][0], who[i][1]: who[i][2]},
			Vector2(_camera_left() - 20.0 - i * 30.0, street.GROUND), 0.5, 8.0)
		_watch(watcher, BUSKER_AT + Vector2(-40 + i * 16, 0), who[i][1])


func _watch(watcher: AnimatedSprite2D, spot: Vector2, anim: String) -> void:
	await _walk(watcher, spot, 30.0)
	watcher.flip_h = false
	watcher.play(anim)


## Nobody minding it, the cart rolls off on its own, wheels turning.
func _c_pull_cart_rolls(id: StringName) -> void:
	var cart: Sprite2D = street.get_node("Props/BalloonCart")
	_sheet(cart, "cart_roll", 8.0)
	var roll := cart.create_tween()
	roll.tween_property(cart, "position:x", cart.position.x + 160.0, 5.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	roll.tween_callback(_still.bind(cart, "cart_roll", 0))
	_count(id)


func _c_pull_bus_stops(id: StringName) -> void:
	bus_stops_for_dog = true
	_count(id)


## The party spreads up the street: windows light up, bunting and blinking lights go up on the roofs.
func _c_pull_festival(id: StringName) -> void:
	for building in _east_buildings():
		_relight(building, "_lights")
		await _wait(0.15)
	var houses := _east_buildings()
	for i in houses.size():
		var house := houses[i]
		var x := house.position.x + house.texture.get_width() * 0.5
		var y := _roof_y(house, x)
		match i % 3:
			0: _anim_prop("fairy_lights_blink", Vector2(x, y - 14.0), 0.5, 4.0, null, 0.8)
			1: _prop(DESTINY + "bunting_string.png", Vector2(x, y - 12.0), 0.5, 0.8)
			2: _prop(DESTINY + "festive_tree_small.png", Vector2(x, y - 14.0), 0.5, 0.8)
		await _wait(0.25)
	var sky: Node = street.get_node("SkyLayer").get_child(0)
	sky.create_tween().tween_property(sky, "modulate", Color(1.05, 0.98, 1.12), 3.0)
	street.city_lights.set_mood(&"miracle")
	_count(id)


## Balloons let go by the crowd drift up and tangle on the overhead cables at the crossroad.
func _c_pull_cable_balloons(id: StringName) -> void:
	var cables: Node2D = street.get_node("Props/wc_overhead_cables_sway_1")
	for i in 4:
		var knot := cables.position + Vector2(24.0 + i * 36.0, 14.0 + 4.0 * sin(i))
		var balloon := _prop(DESTINY + "balloon_single.png", knot + Vector2(0, 160), 0.5, 0.0)
		balloon.modulate = Color.from_hsv(i / 4.0, 0.5, 1.0)
		var rise := balloon.create_tween()  # drifts up from the street until its string catches
		rise.tween_interval(i * 0.5)
		rise.tween_property(balloon, "position", knot + Vector2(0, -4), 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		rise.tween_callback(func():
			balloon.modulate = Color.WHITE
			balloon.position = knot + Vector2(0, -6)
			_sheet(balloon, "balloon_on_cable", 6.0))
	_count(id)


func _c_pull_fireworks(id: StringName) -> void:
	for i in 3:
		var burst := Sprite2D.new()
		burst.texture = load("res://assets/city/fx/firework_burst_32f.png")
		burst.hframes = 32
		burst.position = Vector2(3000 + i * 90, 40 + i * 10)
		street.add_child(burst)
		var play := burst.create_tween()
		play.tween_interval(i * 0.4)
		play.tween_property(burst, "frame", 31, 1.6)
		play.tween_callback(burst.queue_free)
	_count(id)


# ---------------------------------------------------------------- cart, Leave (Apocalypse)

## No sale: the seller trudges off with his bunch to the crossing to sell to the drivers.
func _c_cart_seller_walks(id: StringName) -> void:
	_count(id)
	await _walk(_seller, Vector2(street.CURB_X + 8.0, street.GROUND), 28.0)
	_seller.flip_h = true
	_seller.play("idle")


## The seller's unsold bunch slips from his hand at the crossing, drifts into the power cable and shorts it.
func _c_cart_cable_short(id: StringName) -> void:
	var cable: Sprite2D = street.power_cable
	var at := cable.position + Vector2(64, 6)
	var bunch := _prop(DESTINY + "balloons_bunch.png", Vector2(_camera_left() - 20.0, 170.0), 0.4, 0.0)
	var drift := bunch.create_tween()
	drift.tween_property(bunch, "position", at + Vector2(0, -12), 3.0).set_trans(Tween.TRANS_SINE)
	await drift.finished
	_sparks(at)
	var pop := _anim_prop("balloon_pop", at + Vector2(0, -12), 0.6, 14.0)
	Audio.sfx(&"glass_shatter")  # PLACEHOLDER pop and short
	bunch.queue_free()
	for lamp in _lamps(2030.0):
		_flicker(lamp, 1.6, false)
	_count(id)
	await _wait(0.6)
	pop.queue_free()


func _c_cart_bus_runs_red(id: StringName) -> void:
	bus_mult = maxf(bus_mult, 1.4)
	bus_shake = maxf(bus_shake, 2.0)
	_count(id)


## Thick dark smoke pours from the chimney by the final roof instead of the usual wisps.
func _c_cart_dark_smoke(id: StringName) -> void:
	for node in street.get_node("Buildings").get_children():
		if String(node.name).begins_with("wc_chimney_smoke") and node.position.distance_to(FINAL_CHIMNEY - Vector2(16, 78)) < 30.0:
			node.hide()
	var smoke := Sprite2D.new()
	smoke.centered = false
	smoke.offset = Vector2(-16, -78)  # the plume rises from its bottom emitter
	smoke.position = FINAL_CHIMNEY
	street.get_node("Buildings").add_child(smoke)
	_sheet(smoke, "smoke_dark", 10.0)
	_count(id)


# ---------------------------------------------------------------- where the chains meet

## With no dog to chase it, the balloon drifts into grandma's washing line and bursts on a peg; the shirt
## it caught drops to the street.
func _c_meet_balloon_pops(id: StringName) -> void:
	var balloon: Sprite2D = street.get_node("Props/Balloon")
	while not balloon.visible:
		await street.ticked
	var point := _shirt_point()
	while balloon.visible and not _string_touches(balloon, point):
		await street.ticked
	if not balloon.visible:
		return
	var pop := _anim_prop("balloon_pop", balloon.position, 0.5, 14.0)
	Audio.sfx(&"crash_boing")  # PLACEHOLDER pop
	balloon.hide()
	_count(id)
	var shirt := _line_shirts[1]
	_once(_grandma, "shocked")
	await _drop(shirt, street.GROUND - 8.0, -4.0)
	pop.queue_free()


## The busker's crowd dips their hands in the glowing paint the cat tracked past and paints the alley wall.
func _c_meet_glow_art(id: StringName) -> void:
	for i in 4:
		var at := ALLEY_MURAL + Vector2(-22 + i * 15, 30 + (i % 2) * 10)
		var splash := _anim_prop("glow_art_splats", at, 0.5, 1.0, street.get_node("Buildings"), 0.6)
		splash.frame = i
		await _wait(0.4)
	_count(id)


## The balloon the rider tied to his bag slips free when the crow pulls the cart's, and the two drift off tied together.
func _c_meet_two_balloons(id: StringName) -> void:
	while not street.rider_balloon:
		await street.ticked
	var at: Vector2 = street.biker.position + Vector2(-6, -60)
	street.set_rider_balloon(false)
	var pair := _anim_prop("balloon_pair", at, 0.5)
	var rise := pair.create_tween()
	rise.tween_property(pair, "position", at + Vector2(-220, -200), 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	rise.tween_callback(pair.queue_free)
	_count(id)


# ---------------------------------------------------------------- ROADMAP 2 and 3: new consequences
# Each stub counts its step as soon as it runs, so the ring and the endings can be tested before the
# art exists. Replace _todo(id) with the scene, and call _count(id) at the moment it shows.

## Says once that a stub ran, shows its template card, and counts its ring step if it is a consequence.
func _todo(id: StringName) -> void:
	if not _todo_said.has(id):
		_todo_said[id] = true
		print("ROADMAP todo: ", id)
	var name := String(id)
	var kind: StringName = &"ordinary"
	var x := 0.0
	if LIST.has(id):
		var spec: Array = LIST[id]
		kind = MEET_SIDE[id] if MEET_SIDE.has(id) else SIDE[spec[0]][spec[1]]
		x = spec[3]
		if MEET_SIDE.has(id):
			name = "+ " + name.trim_prefix("meet_")  # a crossover: two chains meeting
	elif name.begins_with("escalate_"):
		kind = StringName(name.get_slice("_", 1))
		name = "%s props at %s" % [name.get_slice("_", 1), name.get_slice("_", 2)]
	elif name.begins_with("v_"):
		name = "timeout: " + name.trim_prefix("v_")
	template_card(name.replace("_", " "), kind, x)
	if LIST.has(id):
		_count(id)


# ---------------------------------------------------------------- TEMPLATE cards
# Until a stub has its art, it shows a card with its name where it fires, so the wiring can be seen in
# play. Red feeds Apocalypse, gold Miracle, grey is a timeout (Ordinary), blue is what the crow does.
# Delete this section once every stub has its scene. Turn it off with Roadmap.TEMPLATE_CARDS.

const CARD_FONT := preload("res://art/fonts/VT323-Regular.ttf")
const CARD_COLOURS := {&"apocalypse": Color("#b8323c"), &"miracle": Color("#c99a1e"),
	&"ordinary": Color("#6e6e80"), &"crow": Color("#2f78b8")}
const CARD_SECONDS := 4.0
var _card_slot := 0


## Shows `text` on a coloured card over the street, at world x `x` when that is on screen, else ahead of
## the crow. Cards stack down the top of the view, drift up a little and fade after CARD_SECONDS.
func template_card(text: String, kind: StringName, x := 0.0) -> void:
	if not Roadmap.TEMPLATE_CARDS:
		return
	var centre: Vector2 = street.camera.get_screen_center_position()
	var slot := _card_slot % 8
	_card_slot += 1
	var card := Label.new()
	card.text = text
	card.add_theme_font_override("font", CARD_FONT)
	card.add_theme_font_size_override("font_size", 10)
	card.add_theme_color_override("font_color", Color.WHITE)
	var box := StyleBoxFlat.new()
	box.bg_color = CARD_COLOURS.get(kind, Color.DIM_GRAY)
	box.content_margin_left = 3.0
	box.content_margin_right = 3.0
	box.corner_radius_top_left = 2
	box.corner_radius_top_right = 2
	box.corner_radius_bottom_left = 2
	box.corner_radius_bottom_right = 2
	card.add_theme_stylebox_override("normal", box)
	var on_screen := x > 0.0 and absf(x - centre.x) < HALF_VIEW - 60.0
	var at_x := x - 30.0 if on_screen else centre.x - 150.0 + (slot % 3) * 95.0
	card.position = Vector2(at_x, centre.y - 118.0 + slot * 12.0)
	card.z_index = 50
	street.add_child(card)
	street.city_lights.keep_bright(card)
	card.modulate.a = 0.0
	var life := card.create_tween()
	life.tween_property(card, "modulate:a", 1.0, 0.15)
	life.tween_property(card, "position:y", card.position.y - 5.0, CARD_SECONDS)
	life.tween_property(card, "modulate:a", 0.0, 0.6)
	life.tween_callback(card.queue_free)


# ROADMAP 2.1 man in fur coat
## Crow snatches his baguette (38_snatching_item, baguette_carried); he shakes his fist (<npc>_shake_fist).
func _c_snatch_baguette(id: StringName) -> void:
	_todo(id)
## A crumb trail draws pigeons along the pavement (reuse _c_peck_crumbs and _pigeon()).
func _c_snatch_crumb_trail(id: StringName) -> void:
	_todo(id)
## Decoy pigeons join the chase (ROADMAP 4.3: street.add_decoys()).
func _c_snatch_decoys(id: StringName) -> void:
	_todo(id)
## He breaks the baguette and shares it with the girl (<npc>_share_bread).
func _c_fur_shares_bread(id: StringName) -> void:
	_todo(id)
## Man and girl feed birds below the final roof.
func _c_fur_feeds_birds(id: StringName) -> void:
	_todo(id)

# ROADMAP 2.2 bird feeder
## Seed sprays across the snow (seed_spray, new).
func _c_feeder_seed_spray(id: StringName) -> void:
	_todo(id)
## A flock settles on every railing.
func _c_feeder_railing_flock(id: StringName) -> void:
	_todo(id)
## More decoy pigeons over the square (ROADMAP 4.3).
func _c_feeder_decoys(id: StringName) -> void:
	_todo(id)
## The woman in the red cloak walks in from the left and tops up the feeder.
func _c_feeder_top_up(id: StringName) -> void:
	_todo(id)
## Sparrows sing on the final roof.
func _c_feeder_sparrows_sing(id: StringName) -> void:
	_todo(id)

# ROADMAP 2.3 girl in winter coat
## Crow drops her red mitten back (40_dropping_item, mitten_red); she waves (<npc>_wave).
func _c_return_mitten(id: StringName) -> void:
	_todo(id)
## She waves the rider safely across.
func _c_return_waves_rider(id: StringName) -> void:
	_todo(id)
## A red mitten waves from the final window.
func _c_return_mitten_window(id: StringName) -> void:
	_todo(id)
## The cold girl cries (<npc>_cry); her mother (woman_blue strip) hurries her off.
func _c_girl_cries(id: StringName) -> void:
	_todo(id)
## Her mother drags her across on red (mother_drag_child); the bus brakes (bus_brake, bus_delay).
func _c_girl_dragged_red(id: StringName) -> void:
	_todo(id)

# ROADMAP 2.4 man in green
## Coffee flies (coffee_spill), he slips (villager_slip). No voice: a surprise sound only.
func _c_startle_coffee(id: StringName) -> void:
	_todo(id)
## The spilled coffee freezes into an ice glaze (ice_glaze, frozen_puddle).
func _c_startle_ice_glaze(id: StringName) -> void:
	_todo(id)
## The bus slides further on the ice: raise bus_shake and add a slide offset in street._bus_pass().
func _c_startle_bus_slides(id: StringName) -> void:
	_todo(id)
## He hands his coffee (coffee_cup, steam_wisp) to a shivering stranger.
func _c_green_shares_coffee(id: StringName) -> void:
	_todo(id)
## Steaming cups on the final balcony.
func _c_green_steaming_cups(id: StringName) -> void:
	_todo(id)

# ROADMAP 2.5 busker coin case
## Crow snatches a shiny coin (38_snatching_item, coin_spin) and the music stops (busker_stop).
## The rule is built: no crowd, and no festival roofs if they have not shown yet.
func _c_steal_coin(id: StringName) -> void:
	crowd = false
	_later[&"chase"].erase(&"pull_festival")
	_todo(id)
## The crowd drifts away.
func _c_steal_crowd_leaves(id: StringName) -> void:
	_todo(id)
## No music, the roofs stay bare.
func _c_steal_bare_roofs(id: StringName) -> void:
	_todo(id)
## The busker flips a coin to the kids (busker_flip_coin).
func _c_busker_flips_coin(id: StringName) -> void:
	_todo(id)
## A song drifts up to the final roof.
func _c_busker_song_roof(id: StringName) -> void:
	_todo(id)

# ROADMAP 2.6 brick house doorbell
## Crow rings the bell (brass_bell, 41_pecking_box); the door opens early (door_opening).
func _c_ring_door_early(id: StringName) -> void:
	_todo(id)
## Grandma tips the rider a cookie (grandma_door_tip).
func _c_ring_cookie(id: StringName) -> void:
	_todo(id)
## Grandma waves from her doorstep.
func _c_ring_grandma_waves(id: StringName) -> void:
	_todo(id)
## The rider waits on the cold step.
func _c_bell_cold_wait(id: StringName) -> void:
	_todo(id)
## He hurries back and cuts in front of the bus. See the LIST note: the bus has already passed.
func _c_bell_cuts_bus(id: StringName) -> void:
	_todo(id)

# ROADMAP 2.7 boy in winter coat
## Snow lands on him (snow_clump_fall); he laughs and packs a snowball (<npc>_laugh, <npc>_pack_snowball).
func _c_drop_snow_laugh(id: StringName) -> void:
	_todo(id)
## Snowball fight: kids pour from the alley (snowball_fly, snowball_splat).
func _c_drop_snowball_fight(id: StringName) -> void:
	_todo(id)
## Snowmen line the rooftops (snowman).
func _c_drop_roof_snowmen(id: StringName) -> void:
	_todo(id)
## Kids wave from the square.
func _c_drop_kids_wave(id: StringName) -> void:
	_todo(id)
## The bored boy pelts the bus (<npc>_throw); the driver flinches.
func _c_boy_pelts_bus(id: StringName) -> void:
	_todo(id)
## A snowball cracks a lit window (window_crack).
func _c_boy_cracks_window(id: StringName) -> void:
	_todo(id)
## A broken window by the final roof.
func _c_boy_broken_window(id: StringName) -> void:
	_todo(id)

# ROADMAP 2.8 junction box
## Sparks (junction_sparks, spark_burst) and the light jams (traffic_light_jam).
func _c_box_sparks(id: StringName) -> void:
	_todo(id)
## The bus barrels through at speed: bus_mult = 1.5.
func _c_box_bus_barrels(id: StringName) -> void:
	_todo(id)
## Street lamps flicker and fizz (_flicker(), lamp_flicker).
func _c_box_lamps_fizz(id: StringName) -> void:
	_todo(id)
## The lights cycle; a crossing guard (crossing_guard_wave) waves kids over.
func _c_box_lights_cycle(id: StringName) -> void:
	_todo(id)
## Traffic lights twinkle in order below the final roof.
func _c_box_lights_twinkle(id: StringName) -> void:
	_todo(id)

# ROADMAP 2.9 sewer valve
## The mouse turns the valve (mouse_turn_valve); the pipes groan.
func _c_valve_groan(id: StringName) -> void:
	_todo(id)
## Warm steam rises from the square's manholes (manhole_cover, steam_wisp).
func _c_valve_warm_steam(id: StringName) -> void:
	_todo(id)
## People linger and dance in the steam (<npc>_dance).
func _c_valve_people_dance(id: StringName) -> void:
	_todo(id)
## Steam curls over the lit square.
func _c_valve_steam_curls(id: StringName) -> void:
	_todo(id)
## Pressure builds behind the valve.
func _c_valve_pressure(id: StringName) -> void:
	_todo(id)
## A pipe bursts: an icy flood on the square (pipe_burst_flood, ice_glaze).
func _c_valve_pipe_burst(id: StringName) -> void:
	_todo(id)
## A frozen square below the final roof.
func _c_valve_frozen_square(id: StringName) -> void:
	_todo(id)

# ROADMAP 2.10 roof snow ledge
## The crow knocks the snow loose (42_pushing_snow, roof_snow_slide).
func _c_knock_snow_loose(id: StringName) -> void:
	_todo(id)
## Snow buries a parked car (car_parked, car_buried_alarm); alarms chain down the street.
func _c_knock_car_alarm(id: StringName) -> void:
	_todo(id)
## Alarms still wailing below the final roof.
func _c_knock_alarms_wail(id: StringName) -> void:
	_todo(id)
## Snow slides into a sled ramp for the kids (sled).
func _c_roof_sled_ramp(id: StringName) -> void:
	_todo(id)
## Sled tracks across the square.
func _c_roof_sled_tracks(id: StringName) -> void:
	_todo(id)

# ROADMAP 3 crossovers
## Two bread piles: a swarm (pigeon_swarm) blots out the chase sky. Visual only; raises the 4.3 risk.
func _c_meet_swarm(id: StringName) -> void:
	_todo(id)
## The thief is one pigeon among dozens (ROADMAP 4.3 decoys).
func _c_meet_dozens(id: StringName) -> void:
	_todo(id)
## Hot coffee hits the glow paint and an anomaly orb rises (anomaly_orb_pulse). Arms hazard 4.5.
func _c_meet_anomaly(id: StringName) -> void:
	_todo(id)
## The girl catches the blowing scarf and returns it.
func _c_meet_scarf_back(id: StringName) -> void:
	_todo(id)
## The warmed busker plays on and the party starts sooner.
func _c_meet_warm_busker(id: StringName) -> void:
	_todo(id)
## The bus runs the red on ice and spins.
func _c_meet_ice_spin(id: StringName) -> void:
	_todo(id)
## Jammed junction and cut line: the whole block blacks out.
func _c_meet_blackout(id: StringName) -> void:
	_todo(id)
## The busker plays in the steam and dancing spreads.
func _c_meet_steam_dance(id: StringName) -> void:
	_todo(id)
## The square's snowman wears the red scarf.
func _c_meet_scarf_snowman(id: StringName) -> void:
	_todo(id)
## The falling snow becomes the kids' fort (snow_fort).
func _c_meet_snow_fort(id: StringName) -> void:
	_todo(id)


# ---------------------------------------------------------------- ROADMAP 1.6 / 7: timeout vignettes
# One small Ordinary moment per choice. They add no steps: chosen() has already added DO_NOTHING_STEPS.

## The rider whistles and rides on.
func _v_bag() -> void:
	_todo(&"v_bag")
## The cat rolls over and sleeps on (reuse cat_sleep).
func _v_cat() -> void:
	_todo(&"v_cat")
## The seller sells one balloon to a passer-by (reuse seller_offer_balloon).
func _v_cart() -> void:
	_todo(&"v_cart")
## He nibbles his baguette.
func _v_fur_man() -> void:
	_todo(&"v_fur_man")
## Sparrows peck at the feeder.
func _v_feeder() -> void:
	_todo(&"v_feeder")
## She picks up her mitten.
func _v_girl() -> void:
	_todo(&"v_girl")
## He sips his coffee (<npc>_sip_coffee).
func _v_green() -> void:
	_todo(&"v_green")
## The busker counts his coins.
func _v_busker() -> void:
	_todo(&"v_busker")
## Grandma opens the door on time.
func _v_doorbell() -> void:
	_todo(&"v_doorbell")
## He kicks the snow.
func _v_boy() -> void:
	_todo(&"v_boy")
## The light cycles normally.
func _v_junction() -> void:
	_todo(&"v_junction")
## Pipes drip.
func _v_valve() -> void:
	_todo(&"v_valve")
## Snow slides off harmlessly.
func _v_roof_snow() -> void:
	_todo(&"v_roof_snow")
