extends SceneTree
## Self-check for reckoning.gd: asserts the story rules, then replays random runs and prints how
## each decision moves the two stories. Run:
##   Godot --headless --path . -s res://tools/reckon_check.gd

const D := preload("res://scenes/map/reckoning.gd")
const ORDER := [&"bag", &"fur_man", &"feeder", &"girl", &"cat", &"green", &"cart", &"busker", &"boy",
	&"junction", &"doorbell", &"hydrant", &"roof_snow"]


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
	assert(ending(D.reckon(snowed, true)) == &"ordinary", "snow on the glow contains it")
	var fed := apoc.duplicate(); fed[&"fur_man"] = &"leave"
	assert(ending(D.reckon(fed, true)) == &"ordinary", "fed pigeons never form the flock")
	var fest := {&"bag": &"leave", &"cart": &"act", &"girl": &"act"}
	assert(ending(D.reckon(fest, false)) == &"miracle")
	assert(ending(D.reckon(fest, true)) == &"ordinary", "the dog hid from the woken cat")
	var robbed := fest.duplicate(); robbed[&"busker"] = &"act"
	assert(ending(D.reckon(robbed, false)) == &"ordinary", "the stolen coin ends the crowd")
	var art := apoc.duplicate(); art.merge({&"cart": &"act", &"girl": &"act"})
	assert(D.reckon(art, false)[&"apocalypse"] < D.LINKS, "the crowd paints with the glow")
	assert(ending(D.reckon({}, false)) == &"ordinary")
	# Peck the junction box builds whichever story the town is already in
	assert(D.reckon({&"junction": &"act", &"cat": &"act"}, true)[&"apocalypse"] == 2)
	assert(D.reckon({&"junction": &"act", &"cart": &"act"}, false)[&"miracle"] == 3)
	# the fire: wake the cat, steal the hydrant's valve, and the town burns; leave it and the hose wins
	assert(ending(D.reckon({&"cat": &"act", &"hydrant": &"act"}, true)) == &"apocalypse", "the fire and the panic")
	assert(ending(D.reckon({&"cat": &"act", &"hydrant": &"leave"}, true)) == &"ordinary", "the firefighters put it out")
	assert(D.reckon({&"cat": &"act"}, true)[&"apocalypse"] == 2, "spilt paint and the house fire")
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
			var o: StringName = options[rng.randi() % options.size()]
			if o == &"skip":
				continue
			var before := D.reckon(picked, dog_hiding)
			picked[c] = o
			if c == &"cat" and o == &"act" and picked.get(&"cart") != &"act":
				dog_hiding = true
			var after := D.reckon(picked, dog_hiding)
			lines.append("  %-9s %-7s  apocalypse %d->%d  miracle %d->%d" % [c, o,
				before[&"apocalypse"], after[&"apocalypse"], before[&"miracle"], after[&"miracle"]])
		var links := D.reckon(picked, dog_hiding)
		tally[ending(links)] += 1
		if show and run < 6:
			print("RUN %d" % (run + 1))
			for l in lines: print(l)
			for w in links[&"why"]: print("    - ", w)
			print("  => %s (apocalypse %d/4, miracle %d/4)\n" % [ending(links), links[&"apocalypse"], links[&"miracle"]])
	print("2000 random runs over %s: %s" % [options, tally])
