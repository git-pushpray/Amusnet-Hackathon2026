extends SceneTree
## Self-check for reckoning.gd: asserts the story rules, then replays random runs and prints how
## each decision moves the two stories. Run:
##   Godot --headless --path . -s res://tools/reckon_check.gd

const D := preload("res://scenes/map/reckoning.gd")
const ORDER := [&"bag", &"fur_man", &"feeder", &"girl", &"cat", &"green", &"cart", &"busker", &"boy",
	&"junction", &"doorbell", &"hydrant", &"roof_snow", &"shirt", &"light_1", &"light_2", &"light_3", &"star"]
## Miracle chain steps and the step each needs first (errands.gd).
const NEEDS := {&"shirt": [&"cart", &"act"], &"light_1": [&"shirt", &"act"], &"light_2": [&"light_1", &"act"],
	&"light_3": [&"light_2", &"act"], &"star": [&"girl", &"act"]}
const CHAIN := {&"cat": &"leave", &"cart": &"act", &"shirt": &"act", &"girl": &"act", &"light_1": &"act",
	&"light_2": &"act", &"light_3": &"act", &"star": &"act"}


static func ending(links: Dictionary) -> StringName:
	for side: StringName in [&"apocalypse", &"miracle"]:
		if links[side] >= D.LINKS:
			return side
	return &"ordinary"


func _init() -> void:
	# the rules
	var apoc := {&"bag": &"act", &"feeder": &"act", &"cat": &"act", &"green": &"act", &"junction": &"act"}
	assert(ending(D.reckon(apoc, true)) == &"apocalypse")
	var snowed := apoc.duplicate(); snowed[&"boy"] = &"act"
	assert(ending(D.reckon(snowed, true)) == &"ordinary", "snow contains the trails")
	var fed := apoc.duplicate(); fed[&"fur_man"] = &"leave"
	assert(ending(D.reckon(fed, true)) == &"ordinary", "fed pigeons never form the flock")
	assert(D.fire_saved({&"cat": &"act", &"hydrant": &"leave"}), "the hose wins")
	assert(D.fire_saved({&"cat": &"act", &"hydrant": &"timeout"}), "the hose wins on a timeout too")
	assert(not D.fire_saved({&"cat": &"act", &"hydrant": &"act"}), "a stolen valve lets it burn")
	assert(not D.fire_saved({&"cat": &"leave"}), "no fire without the cat")
	assert(ending(D.reckon(CHAIN, false)) == &"miracle")
	var no_star: Dictionary = CHAIN.duplicate(); no_star.erase(&"star")
	assert(ending(D.reckon(no_star, false)) == &"ordinary", "the chain needs its last step")
	var woken: Dictionary = CHAIN.duplicate(); woken[&"cat"] = &"act"
	assert(ending(D.reckon(woken, true)) == &"ordinary", "a woken cat breaks the chain")
	assert(D.reckon(no_star, false)[&"miracle"] / D.LINKS < D.ORDINARY_FILL, "7 of 8 stays under Ordinary")
	assert(ending(D.reckon({}, false)) == &"ordinary")
	# Peck the junction box builds whichever story the town is already in
	assert(D.reckon({&"junction": &"act", &"cat": &"act"}, true)[&"apocalypse"] == 2)
	# the fire: wake the cat, steal the hydrant's valve, and the town burns; leave it and the hose wins
	assert(ending(D.reckon({&"cat": &"act", &"hydrant": &"act"}, true)) == &"apocalypse", "the fire and the panic")
	assert(ending(D.reckon({&"cat": &"act", &"hydrant": &"leave"}, true)) == &"ordinary", "the firefighters put it out")
	assert(D.reckon({&"cat": &"act"}, true)[&"apocalypse"] == 2, "the woken cat and the house fire")
	print("reckon rules: ok\n")

	# random runs: act, leave, the clock runs out, or the crow flies past without pressing E
	_runs([&"act", &"leave", &"timeout", &"skip"], true)
	_runs([&"act", &"leave"], false)  # a player who always decides
	quit()


func _runs(options: Array, show: bool) -> void:
	var rng := RandomNumberGenerator.new()
	var tally := {&"apocalypse": 0, &"ordinary": 0, &"miracle": 0}
	for run in 2000:
		rng.seed = run
		var picked := {}
		var dog_hiding := false
		var order := ORDER.duplicate()
		if rng.randf() < 0.5:  # on the ignored-bag route the cart can come before the cat
			order.erase(&"cart"); order.insert(order.find(&"cat"), &"cart")
		var lines: Array[String] = []
		for c: StringName in order:
			if c == &"busker" and not (picked.get(&"cart") == &"act" and not dog_hiding):
				continue  # offered only to a crowd
			if c == &"hydrant" and picked.get(&"cat") != &"act":
				continue  # no fire, no firefighters at the hydrant
			if c == &"doorbell" and picked.get(&"bag") == &"act":
				continue  # the pecked rider never reaches the door with the crow
			if NEEDS.has(c) and picked.get(NEEDS[c][0]) != NEEDS[c][1]:
				continue  # the chain step before it was never done
			var o: StringName = options[rng.randi() % options.size()]
			if NEEDS.has(c) and o != &"act":
				continue  # a step is done or not: no ring
			if o == &"skip":
				continue
			var before := D.reckon(picked, dog_hiding)
			picked[c] = o
			if c == &"cat" and o == &"act" and picked.get(&"cart") != &"act":
				dog_hiding = true
			var after := D.reckon(picked, dog_hiding)
			lines.append("  %-9s %-7s  apocalypse %d->%d  miracle %.1f->%.1f" % [c, o,
				before[&"apocalypse"], after[&"apocalypse"], before[&"miracle"], after[&"miracle"]])
		var links := D.reckon(picked, dog_hiding)
		tally[ending(links)] += 1
		if show and run < 6:
			print("RUN %d" % (run + 1))
			for l in lines: print(l)
			for w in links[&"why"]: print("    - ", w)
			print("  => %s (apocalypse %d/4, miracle %.1f/4)\n" % [ending(links), links[&"apocalypse"], links[&"miracle"]])
	print("2000 random runs over %s: %s" % [options, tally])
