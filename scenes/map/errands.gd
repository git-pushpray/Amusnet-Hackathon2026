extends Node
## The Miracle chain (docs/GAME_DESIGN.md, Destiny III). The crow carries things back to their owners,
## and the thanks it gets dresses the street for Christmas:
##   1. the cat is left asleep (the cat choice, Leave)
##   2. a balloon is pulled from the cart (the cart choice, Pull); its string knocks a shirt off
##      grandma's line into the street (dominoes._c_pull_laundry / _c_meet_balloon_pops call shirt())
##   3. the crow carries the shirt back up to her balcony; she pegs it out again and drops a box with
##      three strings of Christmas lights
##   4. the crow carries the girl's dropped mitten back to her (the girl choice, Return); she hands
##      over a tree star
##   5. the crow hangs the three strings across the gaps between houses (SPANS), wall to wall
##   6. the crow puts the star on the big fir in the town square, where the
##      fountain was; the people gathered round it cheer
## reckoning.gd counts the steps; only the whole chain reaches the Miracle.
##
## Picking up and putting down use E without the ring; only the girl is a choice. While the crow
## carries something, E goes only to the errands (street._interact_pressed) and the crow flies in its
## carry poses, the item hanging from its beak (attach()), with an arrow pointing to where it goes.
## Items waiting to be picked up flash their white outline the whole time, like the walnut.

const DETAILS := "res://assets/city/details/"
const OUTLINE := "res://scenes/map/outline.gdshader"
const PICK_REACH := 36.0      # crow centre to an item on the ground
const GIVE_REACH := 48.0      # crow centre to where an item goes
const VILLAGER_REACH := 72.0
const GRANDMA_HANDS := Vector2(0, -14)   # from her feet on the balcony
const BOX_AT := Vector2(986, 220)        # where grandma's box lands, under her balcony
const COILS := 3
## The gaps the strings hang across, [left building, right building, height]: the blue house to the
## burgundy house, the alley mouth, and the pizza shop to the grocery. Each string runs from one wall's
## edge to the other's (_edge()).
const SPANS: Array = [["wc_house_bluegray", "wc_house_narrow_burgundy", 95.0], ["wc_house_narrow_burgundy", "wc_cafe", 100.0],
	["wc_pizza", "wc_grocery", 95.0]]
const SAG := 8.0
const FOUNTAIN := "Props/wc_fountain_frozen_1"  # the town-square fountain the tree replaces
const TREE_SIZE := 1.15
const TREE_FEET := Vector2(2455, 226)    # the trunk's foot, where the fountain stood
## The people gathered round the tree: [villager strip, x from the tree's middle, feet below GROUND].
const GATHERED: Array = [["woman_blue", -82.0, 1.0], ["man_fur", -64.0, 3.0], ["boy_winter", 58.0, 3.0],
	["woman_red_cloak", 74.0, 1.0], ["man_green", 92.0, 2.0]]
const GARLAND_ROWS: Array[float] = [0.2, 0.36, 0.52, 0.67, 0.8]  # down the tree, as shares of its height, above the gifts
const TOP_STAR := 0.6                    # the star on the tree, bigger than in the beak
const WIRE := Color(0.12, 0.22, 0.14)
const BULBS: Array[Color] = [Color(1.0, 0.3, 0.3), Color(1.0, 0.85, 0.3), Color(0.35, 0.7, 1.0), Color(0.4, 1.0, 0.5)]
const UNLIT := Color(0.35, 0.35, 0.4)
const TWINKLE := 0.45                    # seconds between the bulbs' colour steps

var street: Node2D
var carrying: Sprite2D = null  # the item in the crow's beak
var _hang := Vector2.ZERO      # where it hangs under the beak, facing right
var _coils_left := 0
var _star_ready := false       # the crow has the star or it lies waiting
var lights_hung := 0
var tree: Sprite2D
var tree_top := Vector2.ZERO
var _gathered: Array[AnimatedSprite2D] = []
var _goal := Callable()    # where the carried item goes, for the arrow
var _pickup_targets: Array[Sprite2D] = []
var _open_spans: Array[Vector2] = []  # middles of the gaps still waiting for a string
var pickup_near := false   # an item could be picked up now: the other interactions wait (interactions._choice)


func setup(owner_street: Node2D) -> void:
	street = owner_street
	_plant_tree()


## Next pickup or delivery for the street's objective arrow.
func guidance_target(from: Vector2) -> Vector2:
	if carrying:
		return _goal.call() if _goal.is_valid() else Vector2.INF
	var closest := Vector2.INF
	var distance := INF
	for item in _pickup_targets:
		if not is_instance_valid(item) or not item.is_visible_in_tree():
			continue
		var at := _at(item)
		var candidate := from.distance_squared_to(at)
		if candidate < distance:
			closest = at
			distance = candidate
	return closest


## The big fir in the town square in place of the fountain, with people gathered round looking up at it.
func _plant_tree() -> void:
	var fountain := street.get_node_or_null(FOUNTAIN) as CanvasItem
	if fountain:
		fountain.hide()
	tree = Sprite2D.new()
	tree.texture = load("res://assets/city/large/town_christmas_tree.png")
	tree.centered = false
	tree.scale = Vector2.ONE * TREE_SIZE
	var used := tree.texture.get_image().get_used_rect()
	tree.position = TREE_FEET - Vector2(used.get_center().x, used.end.y) * TREE_SIZE
	street.get_node("Props").add_child(tree)
	street.city_lights.add_actor(tree)  # lamps light the side facing them, as on the people
	tree_top = tree.position + Vector2(used.get_center().x, used.position.y - 2.0) * TREE_SIZE
	for g: Array in GATHERED:
		var person: AnimatedSprite2D = street.dominoes._actor({"idle": "npc:" + g[0]},
			Vector2(TREE_FEET.x + g[1], street.GROUND + g[2]), 0.5)
		person.flip_h = g[1] > 0.0  # all facing the tree
		_gathered.append(person)


## Keeps the carried item under the crow's beak. Called each frame from street._attach().
## Hidden in poses with no beak points (a scripted move), shown again when the carry poses return.
func attach() -> void:
	if street.control and not street.ring.hud.is_deciding() and Input.is_action_just_pressed(&"drop"):
		_drop_by_hand()
		return
	var crow: AnimatedSprite2D = street.crow
	var points: Array = street.beaks.get(String(crow.animation), [])
	carrying.visible = not points.is_empty()
	if points.is_empty():
		return
	var point: Vector2 = points[mini(crow.frame, points.size() - 1)]
	var hang := _hang
	if crow.flip_h:
		point.x = 48 - point.x
		hang.x = -hang.x
	carrying.position = crow.position + (crow.offset + point) * crow.scale + hang
	carrying.rotation = sin(Time.get_ticks_msec() / 250.0) * 0.18  # swings as the crow flies


# ---------------------------------------------------------------- the steps

## Step 3. The shirt has landed in the street: the crow takes it back up to grandma's balcony.
func shirt(item: Sprite2D) -> void:
	var dominoes = street.dominoes
	dominoes._still(item, "shirt_flutter", 0)
	_outline(item, Vector2(item.texture.get_width() / float(item.hframes), item.texture.get_height()))
	var gran: AnimatedSprite2D = dominoes._grandma
	var hands := func() -> Vector2: return street.to_local(gran.global_position) + GRANDMA_HANDS
	await _pick_up(item, Vector2(0, 4), hands)
	_outline(gran)
	await _give(hands, gran)
	var back := _let_go()
	back.rotation = 0.0
	back.reparent(street.get_node("Props"))
	var line_spot: Vector2 = dominoes.LINE_AT + Vector2(dominoes.SHIRT_X[1] - 7.5, 4.0) * dominoes.LINE_SIZE
	back.centered = false
	var peg := back.create_tween().set_parallel()
	peg.tween_property(back, "position", line_spot, 0.5).set_trans(Tween.TRANS_SINE)
	peg.tween_property(back, "scale", Vector2.ONE * dominoes.LINE_SIZE, 0.5)
	await peg.finished
	dominoes._sheet(back, "shirt_flutter", 7.0)
	gran.play("idle")  # pegging the washing out again
	dominoes.step(&"shirt")
	await dominoes._wait(0.6)
	_lights_box(street.to_local(gran.global_position) + GRANDMA_HANDS)


## Step 4. The girl's mitten tumbles off as she walks; the crow can carry it back to her, and only
## then does her choice open. Return: she takes it, waves, and hands over the star. Leave or the
## clock running out: the crow drops it in the snow for good.
func mitten() -> void:
	var her = street.interactions._villager("girl_winter")
	her.outline(false)
	var item: Sprite2D = street.dominoes._anim_prop("mitten_drop", Vector2(_at(her).x, street.GROUND - 6.0), 0.4, 8.0)
	_outline(item, Vector2(32, 32))
	await _pick_up(item, Vector2(0, 4), func() -> Vector2: return _at(her) + Vector2(0, -20))
	var pick := 0
	while true:
		var near: bool = carrying == item and street._crow_centre().distance_to(_at(her) + Vector2(0, -20)) < VILLAGER_REACH
		her.outline(near)
		if street._interact_pressed(near, true):
			her.hold(street.crow.position.x)
			pick = await street._offer(her, street.dominoes.LABELS[&"girl"], &"girl")
			her.release()
			break
		await street.ticked
	her.outline(false)
	var dropped := _let_go()
	street.control = true
	if pick == 0:
		street.dominoes._drop(dropped, street.GROUND - 6.0)
		return
	dropped.queue_free()
	her.carry(load(DETAILS + "mitten_red.png"))
	await street.dominoes._wait(2.6)  # _c_return_mitten: she waves
	var star: Sprite2D = street.dominoes._prop(DETAILS + "tree_star.png", _at(her) + Vector2(8, -22), 0.4, 0.2)
	street.dominoes._drop(star, street.GROUND - 6.0, 6.0)
	await street.dominoes._wait(0.5)
	_outline(star)
	await _pick_up(star, Vector2(0, 5), func() -> Vector2: return tree_top)
	_star_ready = true
	await _top_tree()


## Grandma's thanks: a box of three light strings falls from her balcony into the street.
func _lights_box(from: Vector2) -> void:
	var box: Sprite2D = street.dominoes._prop(DETAILS + "cardboard_box_small.png", from, 0.5, 0.0)
	var coil := Sprite2D.new()  # a coil peeking out of the box
	coil.texture = load(DETAILS + "light_coil.png")
	coil.position = Vector2(0, -10)
	box.add_child(coil)
	await street.dominoes._drop(box, BOX_AT.y, BOX_AT.x - from.x)
	Audio.sfx(&"walnut_bounce")
	_outline(box)
	_coils_left = COILS
	for span: Array in SPANS:
		_span(span)
	while _coils_left > 0:
		var item := Sprite2D.new()
		item.texture = coil.texture
		item.scale = Vector2.ONE * 0.5
		item.position = box.position
		street.get_node("Props").add_child(item)
		street.city_lights.add_actor(item)
		item.hide()  # the box is what is outlined; the coil shows once it is in the beak
		await _pick_up(item, Vector2(0, 6), _nearest_span, box)
		_coils_left -= 1
		if _coils_left == 0:
			coil.hide()
		while is_instance_valid(item) and not item.is_queued_for_deletion():  # hung before the next is taken, even if dropped on the way
			await street.ticked
	box.material.set_shader_parameter("active", false)
	box.create_tween().tween_property(box, "modulate:a", 0.0, 1.0)  # empty: grandma takes it in


## Step 5. One gap waits for a string: a ghost of an unlit string, outlined while the crow is near it
## with a coil. E hangs the string and it lights up.
func _span(span: Array) -> void:
	var left: Sprite2D = street.get_node("Buildings/" + span[0])
	var right: Sprite2D = street.get_node("Buildings/" + span[1])
	var a := Vector2(_edge(left, span[2], true), span[2])
	var length := int(_edge(right, span[2], false) - a.x)
	var ghost := Sprite2D.new()
	ghost.texture = _string_texture(length, false, 0)
	ghost.centered = false
	ghost.position = a + Vector2(0, -1)
	ghost.modulate.a = 0.0
	street.get_node("Props").add_child(ghost)
	_outline(ghost)
	var mid := a + Vector2(length / 2.0, SAG / 2.0)
	_open_spans.append(mid)
	while true:
		var coil := carrying != null and carrying.texture.resource_path.ends_with("light_coil.png")
		ghost.modulate.a = move_toward(ghost.modulate.a, 0.7 if coil else 0.0, get_process_delta_time() * 2.0)
		var near: bool = coil and street._crow_centre().distance_to(mid) < GIVE_REACH + length / 3.0
		ghost.material.set_shader_parameter("active", near)
		if street._interact_pressed(near, true):
			break
		await street.ticked
	ghost.queue_free()
	_open_spans.erase(mid)
	_let_go().queue_free()
	Audio.sfx(&"crow_peck")
	_lit_string(a, length, 0.0)
	lights_hung += 1
	street.dominoes.step(StringName("light_%d" % lights_hung))


## Step 6. The big fir's top is outlined while the crow brings the star.
## The star goes up, garlands light down the tree from top to bottom, and the crowd round it cheers.
func _top_tree() -> void:
	var ghost: Sprite2D = street.dominoes._prop(DETAILS + "tree_star.png", tree_top, TOP_STAR, 0.0)
	ghost.modulate.a = 0.0
	_outline(ghost)
	while true:
		var ready := _star_ready and carrying != null and carrying.texture.resource_path.ends_with("tree_star.png")  # any time: holding the star blocks taking coils, so a lights gate could lock the run
		ghost.modulate.a = move_toward(ghost.modulate.a, 0.5 if ready else 0.0, get_process_delta_time() * 2.0)
		var near: bool = ready and street._crow_centre().distance_to(tree_top) < GIVE_REACH
		ghost.material.set_shader_parameter("active", near)
		if street._interact_pressed(near, true):
			break
		await street.ticked
	ghost.queue_free()
	var star := _let_go()
	star.rotation = 0.0
	var settle := star.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	settle.tween_property(star, "position", tree_top, 0.35)
	await settle.finished
	street.city_lights.keep_bright(star)
	var shine := star.create_tween().set_loops()
	shine.tween_property(star, "scale", Vector2.ONE * TOP_STAR * 1.12, 0.6).set_trans(Tween.TRANS_SINE)
	shine.tween_property(star, "scale", Vector2.ONE * TOP_STAR, 0.6).set_trans(Tween.TRANS_SINE)
	var height := TREE_FEET.y - tree_top.y
	for i in GARLAND_ROWS.size():
		var y := tree_top.y + height * GARLAND_ROWS[i]
		var x0 := _edge(tree, y, false) + 2.0
		_lit_string(Vector2(x0, y), int(_edge(tree, y, true) - 2.0 - x0), 0.2 * (i + 1))
	street.dominoes.step(&"star")
	_star_ready = false
	Audio.sfx(&"destiny_miracle")
	for i in _gathered.size():
		var person := _gathered[i]
		var rest := person.offset.y
		var cheer := person.create_tween().set_loops(4)
		cheer.tween_interval(0.1 * i)
		cheer.tween_property(person, "offset:y", rest - 6.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		cheer.tween_property(person, "offset:y", rest, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		cheer.tween_interval(0.35)


# ---------------------------------------------------------------- carrying

## Outlines the item (or the coil box) when within reach,
## waits for E within PICK_REACH, and puts the item in the crow's beak. `goal` is where it goes next.
func _pick_up(item: Sprite2D, hang: Vector2, goal: Callable, outlined: Sprite2D = null) -> void:
	var mark := outlined if outlined else item
	_pickup_targets.append(mark)
	while true:
		var near: bool = carrying == null and street._crow_centre().distance_to(_at(mark)) < PICK_REACH \
			and not street.interactions._story_target_outlined()  # an outlined bag, cat or cart gets the E
		pickup_near = near
		mark.material.set_shader_parameter("active", near)
		if street._interact_pressed(near, true):
			break
		await street.ticked
	_pickup_targets.erase(mark)
	pickup_near = false
	mark.material.set_shader_parameter("active", false)
	if item != mark:
		item.show()
	if item.get_parent() != street:
		item.reparent(street)  # drawn after the crow, so it hangs in front of its beak
	item.centered = true
	carrying = item
	_hang = hang
	_goal = goal
	_carry_size = Vector2(mark.material.get_shader_parameter("cell")) if item == mark else Vector2.ZERO
	Audio.sfx(&"crow_peck")
	if not street.airborne:  # on the ground it bends down for it
		street.control = false
		street._bird("27_picking_up_walnut_bare", street.FEET)
		await street.crow.animation_finished
		street.control = true
	await street.ticked  # this E is spent: it must not also reach the next step


## Waits for E near where the carried item goes, with `target` outlined while the crow is near.
func _give(spot: Callable, target: CanvasItem) -> void:
	while true:
		var near: bool = carrying != null and street._crow_centre().distance_to(spot.call()) < GIVE_REACH
		target.material.set_shader_parameter("active", near)
		if street._interact_pressed(near, true):
			break
		await street.ticked
	target.material.set_shader_parameter("active", false)
	await street.ticked  # this E is spent


## Takes the item out of the beak and returns it, left where it is.
func _let_go() -> Sprite2D:
	var item := carrying
	carrying = null
	item.show()
	return item


var _carry_size := Vector2.ZERO  # the carried item's outline cell, kept for when it is dropped


## Q: the crow lets go of what it carries. It falls into the street, outlined again, and E picks it up.
## Whatever was waiting for it (grandma, the girl, a gap, the tree top) waits until it is back in the beak.
func _drop_by_hand() -> void:
	var item := _let_go()
	var hang := _hang
	var goal := _goal
	item.rotation = 0.0
	var lit := item.material as ShaderMaterial
	if lit == null or lit.shader.resource_path != OUTLINE:  # a coil was taken from its outlined box
		_outline(item, _carry_size)
	Audio.sfx(&"walnut_bounce")
	await street.dominoes._drop(item, street.GROUND - 6.0)
	if is_instance_valid(item):
		await _pick_up(item, hang, goal)


## The rooftop ending takes the crow over: whatever it still carries drops and fades.
func drop_carried() -> void:
	if carrying == null:
		return
	var item := _let_go()
	street.dominoes._drop(item, street.GROUND - 4.0)
	item.create_tween().tween_property(item, "modulate:a", 0.0, 1.0)


# ---------------------------------------------------------------- art

## A lit light string from `a`, `length` px long, glowing at dusk and stepping its colours along.
func _lit_string(a: Vector2, length: int, delay: float) -> void:
	var frames: Array[ImageTexture] = []
	for phase in BULBS.size():
		frames.append(_string_texture(length, true, phase))
	var lit := Sprite2D.new()
	lit.texture = frames[0]
	lit.centered = false
	lit.position = a + Vector2(0, -1)
	lit.modulate.a = 0.0
	street.get_node("Props").add_child(lit)
	street.city_lights.keep_bright(lit)
	var fade := lit.create_tween()
	fade.tween_interval(delay)
	fade.tween_property(lit, "modulate:a", 1.0, 0.3)
	var twinkle := lit.create_tween().set_loops()
	for phase in frames.size():
		twinkle.tween_callback(func(): lit.texture = frames[phase])
		twinkle.tween_interval(TWINKLE)


## A string hung across `length` px: a sagging 1 px wire with a 2x2 bulb every 6 px. Lit bulbs take
## the colours in turn from `phase`; unlit ones are gray, for the ghost.
static func _string_texture(length: int, lit: bool, phase: int) -> ImageTexture:
	var image := Image.create(length, int(SAG) + 5, false, Image.FORMAT_RGBA8)
	var ys: Array[int] = []
	for x in length:
		var t := x / maxf(length - 1.0, 1.0)
		var y := 1 + roundi(4.0 * SAG * t * (1.0 - t))
		ys.append(y)
		image.set_pixel(x, y, WIRE)
	for i in range(3, length - 3, 6):
		var colour: Color = BULBS[(i / 6 + phase) % BULBS.size()] if lit else UNLIT
		image.fill_rect(Rect2i(i, ys[i] + 1, 2, 2), colour)
	return ImageTexture.create_from_image(image)


## Gives `node` its own flashing white outline, lit like the other actors.
func _outline(node: CanvasItem, cell := Vector2.ZERO) -> void:
	var lit := ShaderMaterial.new()
	lit.shader = load(OUTLINE)
	lit.set_shader_parameter("cell", cell)
	lit.set_shader_parameter("region", Vector4(0, 0, cell.x, cell.y))  # a sheet's outline is clipped to its frame
	lit.set_shader_parameter("width", 1.0 / maxf(node.scale.x, 0.01) if node is Node2D else 1.0)
	node.material = lit
	street.city_lights.add_actor(node)


## The middle of the nearest gap still waiting for a string.
func _nearest_span() -> Vector2:
	var crow: Vector2 = street._crow_centre()
	var best := Vector2.INF
	for mid in _open_spans:
		if crow.distance_to(mid) < crow.distance_to(best):
			best = mid
	return best


## The x of `sprite`'s outermost opaque pixel on street row `y`: its right edge, or its left edge.
## For a sprite drawn from its top-left corner (centered = false), as the buildings and the tree are.
func _edge(sprite: Sprite2D, y: float, right: bool) -> float:
	var image := sprite.texture.get_image()
	if image.is_compressed():
		image.decompress()
	var origin := sprite.region_rect.position if sprite.region_enabled else Vector2.ZERO
	var row := clampi(int((y - sprite.position.y) / sprite.scale.y + origin.y), 0, image.get_height() - 1)
	var width := image.get_width()
	for i in width:
		var x := width - 1 - i if right else i
		if image.get_pixel(x, row).a > 0.5:
			return sprite.position.x + (x - origin.x + (1.0 if right else 0.0)) * sprite.scale.x
	return sprite.position.x


## Where `node` is in the street's pixels (the crow's coordinates).
func _at(node: Node2D) -> Vector2:
	return street.to_local(node.global_position)
