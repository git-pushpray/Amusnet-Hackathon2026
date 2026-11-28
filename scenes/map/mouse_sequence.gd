extends Node2D
## ROADMAP 6: the mouse sequence, under the street in the sewer layer at street.UNDER. It runs between
## the light beam finding the walnut and the pigeon steal, only while Roadmap.MOUSE is on.
## No mouse art exists yet (ROADMAP 8.2); every sheet name below is from that list.
##
## Design rule: the crow-to-mouse and mouse-to-crow transitions never change destiny. Nothing here
## may call hud.push_destiny() or dominoes._count() except through the valve choice.

const Roadmap := preload("res://scenes/map/roadmap.gd")
const Dominoes := preload("res://scenes/map/dominoes.gd")

# ROADMAP 6.2 ground platformer controller. Tune by feel once the sewer tiles exist.
const RUN_SPEED := 70.0
const JUMP_SPEED := 170.0
const GRAVITY := 520.0
const COYOTE := 0.1        # seconds a jump still works after running off a ledge
const JUMP_BUFFER := 0.1   # seconds a jump press is remembered before landing
const CELL := Vector2i(32, 32)  # suggested mouse cell (8.2)

var street: Node2D
var mouse: AnimatedSprite2D
var active := false        # the player steers the mouse
var carrying := true       # the mouse holds the walnut
var velocity := Vector2.ZERO
var _on_floor := false
var _since_floor := 0.0
var _jump_held_for := INF
var floors: Array[Rect2] = []  # TODO the sewer's ledges and pipes as simple rects (6.2 tile collisions)


func setup(owner_street: Node2D) -> void:
	street = owner_street


## ROADMAP 6.1 flow, steps 2-5 (step 1 is built: the grate drop, the look down and the beam).
func play() -> void:
	# 2. a mouse runs in and catches the walnut (mouse_run, mouse_catch_walnut);
	#    the camera eases onto the mouse and control transfers (reuse the street's down-move).
	await _step("mouse catches the walnut")
	# 3. one sewer screen: ledges, pipes, a drip, the valve choice (2.9) and the flush gate (4.9).
	street.dominoes.at_sewer()
	await valve()
	await _flush_gate()
	# 4. the mouse loses the walnut (mouse_lose_walnut); it rolls into an updraft or a bucket and up a drain.
	await _step("mouse loses the walnut up a drain")
	# 5. the walnut pops out of a street drain; the camera moves up (the _pan_to_crow() pattern) and
	#    the street's pigeon steal or the crow takes over.
	await _step("walnut pops out of a drain")


## TEMPLATE: one step of the sequence that has no scene yet: printed, shown as a card, given a moment.
func _step(text: String) -> void:
	print("ROADMAP todo: ", text)
	street.dominoes.template_card(text, &"crow", 0.0)
	await street.dominoes._wait(1.2)


## ROADMAP 2.9 sewer valve, Turn. TEMPLATE: until the mouse can walk up to it, the valve (a manhole
## cover standing in for the wheel, 8.2) sits on the sewer ledge and its ring opens at once.
func valve() -> void:
	if not Roadmap.INTERACTIONS[&"valve"]:
		return
	var wheel: Sprite2D = street.interactions._prop("manhole_cover.png", street.UNDER + Vector2(-46, -8))
	await street.dominoes._wait(0.5)
	if await street._offer(wheel, Dominoes.LABELS[&"valve"], &"valve") == 1:
		await _step("mouse turns the valve")
	wheel.queue_free()


## ROADMAP 4.9 flush gate. Telegraph: a rumble and water sound from the left, then the gate closes
## (flush gate, 6 frames) and the mouse is washed back (mouse_washed_away), then the feather tear.
## TEMPLATE: shown as a step; it does not end the run yet.
func _flush_gate() -> void:
	await _step("flush gate rumbles (hazard)")


## ROADMAP 6.2 optional: the mouse meets the cat (design doc "Cat encounter").
func _cat_encounter() -> void:
	print("ROADMAP todo: mouse meets the cat")


## ROADMAP 6.2: run, jump, carry and push, with gravity, coyote time and a jump buffer.
func _physics_process(delta: float) -> void:
	if not active or mouse == null:
		return
	var dir := float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	velocity.x = dir * RUN_SPEED
	velocity.y += GRAVITY * delta
	_since_floor = 0.0 if _on_floor else _since_floor + delta
	_jump_held_for = 0.0 if Input.is_physical_key_pressed(KEY_W) else _jump_held_for + delta
	if _jump_held_for <= JUMP_BUFFER and _since_floor <= COYOTE:
		velocity.y = -JUMP_SPEED
		_since_floor = INF
		_jump_held_for = INF
	mouse.position += velocity * delta
	_collide()
	if dir != 0.0:
		mouse.flip_h = dir < 0.0


## Lands the mouse on the first floor rect under its feet. TODO walls and ceilings, and pushing.
func _collide() -> void:
	_on_floor = false
	for floor_rect in floors:
		var feet := mouse.position
		if velocity.y >= 0.0 and feet.x >= floor_rect.position.x and feet.x <= floor_rect.end.x \
				and feet.y >= floor_rect.position.y and feet.y <= floor_rect.position.y + 6.0:
			mouse.position.y = floor_rect.position.y
			velocity.y = 0.0
			_on_floor = true
			return
