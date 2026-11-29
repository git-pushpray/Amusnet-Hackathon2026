extends RefCounted
## The reckoning. The town's fate is two stories, each four links long, and a choice is a link only in
## the right context; the same act can build either story, undo one, or do nothing. Ordinary sits at
## ORDINARY_FILL on the ring, so only a finished story (4/4 = 1.0) beats it.
##   Apocalypse: SPILL (the woken cat bolts, the spark of the fire chain) + 2 CARRY (people or birds
##     scattered to take the trouble across town) + DARK (the power fails). CONTAIN (snow) takes a CARRY back.
##   Miracle, the Christmas street: a chain of eight steps (errands.gd). The cat left asleep, a balloon
##     pulled, grandma's shirt carried back, the girl's mitten carried back, three light strings hung
##     and the star on the fir. Each step fills the ring a little, but only the whole chain finishes it.
const LINKS := 4
const ORDINARY_FILL := 0.8
## The Miracle chain, in order: [choice or step id, outcome].
const MIRACLE_STEPS := [[&"cat", &"leave"], [&"cart", &"act"], [&"shirt", &"act"], [&"girl", &"act"],
	[&"light_1", &"act"], [&"light_2", &"act"], [&"light_3", &"act"], [&"star", &"act"]]
## Links an unfinished chain is worth at most, so it stays under ORDINARY_FILL.
const MIRACLE_PART := 3.0


## The links each story has from the choices made so far: {apocalypse, miracle, why}. Miracle is a
## float: MIRACLE_PART spread over the chain's steps, and LINKS once all are done. Static and pure,
## so tools/reckon_check.gd can test it. `_dog_hiding` (the cat was woken before any balloon was pulled) no longer changes it.
static func reckon(picked: Dictionary, _dog_hiding: bool) -> Dictionary:
	var why: Array[String] = []
	var did := func(choice: StringName, outcome: StringName) -> bool: return picked.get(choice) == outcome
	var woken: bool = did.call(&"cat", &"act")
	var pigeons: bool = did.call(&"fur_man", &"act") or (did.call(&"bag", &"act") and not did.call(&"fur_man", &"leave"))

	# Apocalypse: carriers and the dark build dread on their own; only the woken cat can finish it.
	var spill := 1 if woken else 0
	if woken:
		why.append("cat woken: SPILL")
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
	# the fire (fire_chain.gd): the woken cat brings the garland cable down onto the corner house. Stealing
	# the hydrant's valve lets it rage, and the people who flee in panic carry it across town.
	var panic := 0
	if woken and did.call(&"hydrant", &"act"):
		panic = 2
		why.append("hydrant valve stolen, the fire rages, people flee in panic: 2 CARRY")
	var dark := 0
	if woken:
		dark = 1
		why.append("the cat's garland cable and the snapped line set the corner house alight, the power fails: DARK")
	if did.call(&"cart", &"leave"):
		dark = 1
		why.append("unsold balloons short the cable: DARK")
	if did.call(&"junction", &"act"):
		dark = 1
		why.append("pecked box kills the lamps: DARK")

	# Miracle: the chain fills the ring step by step; only the last step finishes it.
	var steps := 0
	for st: Array in MIRACLE_STEPS:
		if did.call(st[0], st[1]):
			steps += 1
			why.append("Miracle step: %s %s" % [st[0], st[1]])
	var miracle: float = LINKS if steps == MIRACLE_STEPS.size() else MIRACLE_PART * steps / MIRACLE_STEPS.size()
	return {
		&"apocalypse": spill + mini(carry + panic, 2) + dark,
		&"miracle": miracle,
		&"why": why}


## The cat's fire burned and the firefighters won: the cat was woken and the hydrant's valve left on
## (Leave or timeout). On an Ordinary ending the town then lights up round the house they saved.
static func fire_saved(picked: Dictionary) -> bool:
	return picked.get(&"cat") == &"act" and picked.get(&"hydrant") != &"act"
