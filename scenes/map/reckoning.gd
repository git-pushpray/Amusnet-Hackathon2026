extends RefCounted
## The reckoning. The town's fate is two stories, each four links long, and a choice is a link only in
## the right context; the same act can build either story, undo one, or do nothing. Ordinary sits at
## ORDINARY_FILL on the ring, so only a finished story (4/4 = 1.0) beats it.
##   Apocalypse, the glow: SPILL (the woken cat knocks the paint) + 2 CARRY (people or birds scattered to
##     take it across town) + DARK (the power fails, so the glow is all that is lit). CONTAIN (snow) takes
##     a CARRY back. A crowd paints with the glow instead (meet_glow_art), so no CARRY counts with one.
##   Miracle, the festival: RELEASE (a balloon gets free) + CROWD (the dog chases it to the busker, so
##     the dog must not be hiding from the cat, and the coin must not be stolen) + 2 SPREAD (the party
##     warm the town). Only SPILL and CROWD can finish a story: without them it stops at 3/4.
const LINKS := 4
const ORDINARY_FILL := 0.8


## The links each story has from the choices made so far: {apocalypse, miracle, why}. Static and pure,
## so tools/reckon_check.gd can test it. `dog_hiding`: the cat was woken before any balloon was pulled.
static func reckon(picked: Dictionary, dog_hiding: bool) -> Dictionary:
	var why: Array[String] = []
	var did := func(choice: StringName, outcome: StringName) -> bool: return picked.get(choice) == outcome
	var paint: bool = did.call(&"cat", &"act")
	var crowd: bool = did.call(&"cart", &"act") and not dog_hiding and not did.call(&"busker", &"act")
	var pigeons: bool = did.call(&"fur_man", &"act") or (did.call(&"bag", &"act") and not did.call(&"fur_man", &"leave"))

	# Apocalypse: carriers and the dark build dread on their own; only the spilled glow can finish it.
	var spill := 1 if paint else 0
	if paint:
		why.append("cat woken, paint spilt: SPILL")
	var carry := 0
	for c: Array in [[&"feeder", &"act", pigeons, "seed draws a pigeon flock that walks the streets"],
			[&"green", &"act", true, "startled man's coffee freezes, people slip and scatter"],
			[&"girl", &"leave", true, "crying girl dragged across the street"],
			[&"busker", &"act", true, "robbed crowd scatters"]]:
		if did.call(c[0], c[1]) and c[2]:
			carry += 1
			why.append(c[3] + ": CARRY")
	for c: Array in [[&"boy", &"act", "dropped snow buries the trails"], [&"roof_snow", &"act", "roof snow buries the trails"]]:
		if did.call(c[0], c[1]) and carry > 0:
			carry -= 1
			why.append(c[2] + ": CONTAIN")
	if paint and crowd and carry > 0:
		why.append("the crowd paints with the glow instead: no CARRY")
		carry = 0
	# the fire (fire_chain.gd): the woken cat brings the garland cable down onto the corner house. Stealing
	# the hydrant's valve lets it rage, and the people who flee in panic carry it across town.
	var panic := 0
	if paint and did.call(&"hydrant", &"act"):
		panic = 2
		why.append("hydrant valve stolen, the fire rages, people flee in panic: 2 CARRY")
	var dark := 0
	if paint:
		dark = 1
		why.append("the cat's garland cable and the snapped line set the corner house alight, the power fails: DARK")
	if did.call(&"cart", &"leave"):
		dark = 1
		why.append("unsold balloons short the cable: DARK")
	if did.call(&"junction", &"act"):
		dark = 1
		why.append("pecked box kills the lamps: DARK")

	# Miracle: kindness builds warmth on its own; only a crowd round the busker can finish it.
	var release := 1 if did.call(&"cart", &"act") else 0
	if release:
		why.append("balloon pulled free: RELEASE")
	if release and dog_hiding:
		why.append("dog hides from the cat: the balloon pops, no CROWD")
	elif release and did.call(&"busker", &"act"):
		why.append("stolen coin stops the music: no CROWD")
	elif crowd:
		why.append("dog chases the balloon to the busker: CROWD")
	var spread := 0
	for c: Array in [[&"bag", &"leave", release, "the rider's balloon drifts after it to the kids"],
			[&"girl", &"act", true, "the girl, mitten back, waves everyone along"],
			[&"green", &"leave", true, "the man shares his coffee"],
			[&"boy", &"act", true, "a snowball fight starts"],
			[&"doorbell", &"act", true, "grandma comes out with cookies"],
			[&"junction", &"act", crowd, "in the blackout the crowd lights lanterns"],
			[&"roof_snow", &"act", true, "the snow makes a sled run"],
			[&"valve", &"act", true, "warm steam, people dance"]]:
		if did.call(c[0], c[1]) and c[2]:
			spread += 1
			why.append(c[3] + ": SPREAD")
	return {
		&"apocalypse": spill + mini(carry + panic, 2) + dark,
		&"miracle": release + (1 if crowd else 0) + mini(spread, 2),
		&"why": why}
