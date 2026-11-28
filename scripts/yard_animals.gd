extends "res://scripts/yard_props.gd"

const STITCH := preload("res://assets/outdoor-narration/stitch.mp3")
const COW := preload("res://assets/outdoor-narration/cow.mp3")
const MOO := preload("res://assets/cow-moo.wav")
const DARK := Color("4f3b32")
const EYES := Color("292226")
const CREAM := Color("f8e6c9")
const MARKINGS := Color("6e4f3c")
const STITCH_ROUTE := [Vector3(-2.02, 0, 0.84), Vector3(-4.36, 0, -0.2), Vector3(-3.9, 0, -3.59), Vector3(-0.48, 0, -2.2)]
const COW_VISIT_DURATION := 34.0
const COW_WALK_TIME := 3.1
const COW_RESET_DELAY := 14.0
const COW_VISIT_CYCLE := COW_VISIT_DURATION + COW_WALK_TIME * 2 + COW_RESET_DELAY


class CowVisitor:
	var station: Activity
	var model: Node3D
	var head: Node3D
	var home: Vector3
	var field: Vector3
	var clock: float


@onready var player = $"../Genevieve"
var stitch: Activity
var stitch_model: Node3D
var stitch_tail: Node3D
var stitch_index := 0
var animal_time := 0.0
var visitors: Array[CowVisitor] = []


func _ready() -> void:
	_add_stitch()
	_barn_and_pasture()
	_add_cow(0, Vector3(-11.0, 0, 9.80), Vector3(-10.8, 0, 8.55), 2.1, MARKINGS)
	_add_cow(1, Vector3(-10.25, 0, 9.80), Vector3(-8.5, 0, 9.05), -5.2, Color("78554b"))
	_add_cow(2, Vector3(-9.5, 0, 9.80), Vector3(-10.07, 0, 6.18), -11.8, Color("826044"))


func _physics_process(delta: float) -> void:
	if player.in_space:
		return
	animal_time += delta
	_walk_stitch(delta)
	for visitor in visitors:
		_update_cow(visitor, delta)


func _add_stitch() -> void:
	stitch = activity(self, "stitch", "Petting Stitch", "pet Stitch", "Stitch loved those cuddles!", STITCH, 1, STITCH_ROUTE[0])
	stitch.sign.text = "Stitch"
	stitch.sign.position.y = 1.13
	stitch_model = group(stitch, "BrindleDog", Vector3.ZERO)
	var brindle := Color("967050")
	ball(stitch_model, Vector3(0, 0.51, 0.035), Vector3(0.42, 0.43, 0.72), brindle)
	ball(stitch_model, Vector3(0, 0.61, -0.24), Vector3(0.34, 0.38, 0.35), brindle)
	var head := group(stitch_model, "Head", Vector3(0, 0.76, -0.39))
	ball(head, Vector3.ZERO, Vector3(0.37, 0.36, 0.37), brindle)
	ball(head, Vector3(0, -0.08, -0.157), Vector3(0.27, 0.22, 0.25), Color("988e80"))
	ball(head, Vector3(0, -0.055, -0.275), Vector3(0.12, 0.1, 0.085), EYES)
	for side in [-1, 1]:
		ball(head, Vector3(side * 0.11, 0.015, -0.155), Vector3(0.062, 0.065, 0.042), EYES)
		ball(head, Vector3(side * 0.16, 0.08, 0.015), Vector3(0.18, 0.27, 0.15), DARK).rotation.z = side * 0.3
		for end in [-1, 1]:
			ball(stitch_model, Vector3(side * 0.125, 0.205, end * 0.22), Vector3(0.135, 0.42, 0.14), brindle)
			ball(stitch_model, Vector3(side * 0.126, 0.065, end * 0.22 - 0.05), Vector3(0.15, 0.13, 0.19), DARK)
		for index in range(3):
			ball(stitch_model, Vector3(side * 0.186, 0.53, -0.16 + index * 0.18), Vector3(0.048, 0.18, 0.077), MARKINGS).rotation.x = 0.45
	stitch_tail = group(stitch_model, "Tail", Vector3(0, 0.56, 0.36))
	ball(stitch_tail, Vector3(0, 0.095, 0.11), Vector3(0.095, 0.33, 0.097), DARK).rotation.x = 0.64
	stitch.perform_step = func(_index: int) -> Tween:
		return _pet(stitch, stitch_model, 0.71)


func _walk_stitch(delta: float) -> void:
	stitch_tail.rotation.y = sin(animal_time * (17.0 if stitch.busy else 7.0)) * 0.56
	var player_position: Vector3 = player.global_position
	if stitch.busy or stitch.global_position.distance_to(player_position) < 2.5:
		stitch_model.position.y = 0.0
		return

	var target: Vector3 = STITCH_ROUTE[stitch_index]
	var difference := target - stitch.position
	if difference.length_squared() < 0.0144:
		stitch_index = (stitch_index + 1) % STITCH_ROUTE.size()
		return
	stitch.position = stitch.position.move_toward(target, delta * 0.82)
	var heading := atan2(-difference.x, -difference.z)
	stitch_model.rotation.y = lerp_angle(stitch_model.rotation.y, heading, minf(1.0, delta * 6.0))
	stitch_model.position.y = absf(sin(animal_time * 10.0)) * 0.038


func _barn_and_pasture() -> void:
	var barn := group(self, "Barn", Vector3(-10.23, 0, 11.10))
	box(barn, Vector3(0, 1.13, 0.38), Vector3(4.1, 2.26, 0.16), Color("aa6357"))
	for side in [-1, 1]:
		box(barn, Vector3(side * 1.94, 1.13, -0.15), Vector3(0.22, 2.26, 1.25), Color("af6658"))
		box(barn, Vector3(side * 1.01, 2.34, -0.17), Vector3(2.35, 0.17, 1.55), Color("704941")).rotation.z = -side * 0.31
		box(barn, Vector3(side * 1.54, 1.18, -0.85), Vector3(0.09, 1.99, 0.13), CREAM)
	box(barn, Vector3(0, 2.14, -0.82), Vector3(3.18, 0.17, 0.19), CREAM)
	signpost(barn, "Cow Pasture", Vector3(0, 2.96, -0.65))


func _add_cow(index: int, home: Vector3, field: Vector3, starting_time: float, markings: Color) -> void:
	var cow := CowVisitor.new()
	cow.home = home
	cow.field = field
	cow.clock = starting_time
	cow.station = activity(self, "cow%d" % index, "Petting a cow", "pet the cow", "The cow loved those cuddles!", COW, 1, home)
	cow.station.activity_id = &"cow"
	cow.station.sign.text = "Visiting cow"
	cow.station.sign.position.y = 1.94
	cow.station.available = false
	cow.station.hide()
	cow.model = group(cow.station, "CowModel", Vector3.ZERO)
	ball(cow.model, Vector3(0, 0.96, 0.15), Vector3(0.84, 0.88, 1.39), CREAM)
	for side in [-1, 1]:
		for end in [-1, 1]:
			cylinder(cow.model, Vector3(side * 0.257, 0.42, end * 0.43), Vector3(0.18, 0.77, 0.18), CREAM)
			cylinder(cow.model, Vector3(side * 0.26, 0.11, end * 0.43), Vector3(0.183, 0.18, 0.18), DARK)
		ball(cow.model, Vector3(side * 0.35, 1.06, side * 0.19), Vector3(0.18, 0.50, 0.66), markings)
		ball(cow.model, Vector3(side * 0.33, 0.77, -side * 0.37), Vector3(0.16, 0.35, 0.35), markings)
	ball(cow.model, Vector3(0, 0.93, 0.86), Vector3(0.09, 0.61, 0.09), markings).rotation.x = -0.40
	cow.head = group(cow.model, "Head", Vector3(0, 1.30, -0.58))
	ball(cow.head, Vector3(0, 0, -0.03), Vector3(0.52, 0.53, 0.49), markings)
	ball(cow.head, Vector3(0, -0.14, -0.235), Vector3(0.43, 0.25, 0.29), Color("dda9a4"))
	for side in [-1, 1]:
		ball(cow.head, Vector3(side * 0.14, 0.035, -0.207), Vector3(0.085, 0.077, 0.06), EYES)
		ball(cow.head, Vector3(side * 0.11, -0.13, -0.36), Vector3(0.063, 0.041, 0.023), Color("977071"))
		ball(cow.head, Vector3(side * 0.32, 0.13, 0.03), Vector3(0.31, 0.17, 0.17), markings).rotation.z = side * 0.34
	var moo := AudioStreamPlayer3D.new()
	moo.stream = MOO
	moo.volume_db = -10
	cow.head.add_child(moo)
	cow.station.perform_step = func(_step: int) -> Tween:
		moo.play()
		return _pet(cow.station, cow.model, 1.02)
	visitors.append(cow)


func _update_cow(cow: CowVisitor, delta: float) -> void:
	var player_position: Vector3 = player.global_position
	var held := cow.station.busy or (cow.station.available and cow.station.global_position.distance_to(player_position) < 2.5)
	if not held:
		cow.clock += delta
	if cow.clock >= COW_VISIT_CYCLE:
		cow.clock -= COW_VISIT_CYCLE
	var departure := COW_WALK_TIME + COW_VISIT_DURATION
	var walking_out := cow.clock >= 0.0 and cow.clock < COW_WALK_TIME
	var walking_in := cow.clock >= departure and cow.clock < departure + COW_WALK_TIME
	cow.station.visible = walking_out or walking_in or (cow.clock >= COW_WALK_TIME and cow.clock < departure)
	cow.station.available = cow.station.visible and not walking_out and not walking_in
	cow.station.sign.visible = cow.station.available

	var progress := smoothstep(0.0, COW_WALK_TIME, cow.clock)
	if walking_in:
		progress = 1.0 - smoothstep(departure, departure + COW_WALK_TIME, cow.clock)
	cow.station.position = cow.home.lerp(cow.field, progress)
	if walking_in:
		cow.model.rotation.y = lerp_angle(cow.model.rotation.y, PI, delta * 4.0)
	elif walking_out:
		cow.model.rotation.y = 0.0
	cow.model.position.y = absf(sin(animal_time * 8.0)) * 0.08 if walking_out or walking_in else 0.0
	cow.head.rotation.x = sin(animal_time * 2.42) * 0.06


func _pet(station: Activity, model: Node3D, stand_off: float) -> Tween:
	var player_position: Vector3 = player.global_position
	var toward_player := player_position - station.global_position
	model.rotation.y = atan2(-toward_player.x, -toward_player.z)
	var cheer := Label3D.new()
	cheer.text = "♥"
	cheer.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cheer.font_size = 42
	cheer.pixel_size = 0.006
	cheer.modulate = Color("f887b4")
	station.add_child(cheer)
	cheer.position.y = station.sign.position.y + 0.30
	var float_up := cheer.create_tween().set_parallel()
	float_up.tween_property(cheer, "position:y", cheer.position.y + 0.75, 1.40)
	float_up.tween_property(cheer, "modulate:a", 0.0, 1.40)
	float_up.chain().tween_callback(cheer.queue_free)
	return player.pet_animal(station.global_position, stand_off)
