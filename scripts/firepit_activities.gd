extends "res://scripts/yard_props.gd"

const STICKS := preload("res://assets/outdoor-narration/sticks.mp3")
const SMORE := preload("res://assets/outdoor-narration/smore.mp3")
const BENCH := preload("res://assets/outdoor-narration/fireswing1.mp3")
const SWING := preload("res://assets/outdoor-narration/fireswing2.mp3")
const LOUNGER := preload("res://assets/outdoor-narration/lounger.mp3")
const WOOD := Color("9b674e")
const TEAL := Color("588d84")
const CREAM := Color("ffebc9")
const ROPE := Color("e1b982")

@onready var player = $"../Genevieve"
var flames: Array[Node3D] = []
var firelight: OmniLight3D
var flicker_time := 0.0


func _ready() -> void:
	signpost(self, "Firepit", Vector3(0, 2.45, 0))
	cylinder(self, Vector3(0, 0.012, 0), Vector3(6.8, 0.025, 5.5), Color("ceb38a"))
	_campfire()
	_gather_sticks()
	_make_smore()
	_seats()


func _process(delta: float) -> void:
	flicker_time += delta
	for index in range(flames.size()):
		var heat := flicker_time * (5.4 + index * 0.85) + index * 1.3
		flames[index].scale.y = 1.0 + sin(heat) * 0.22
		flames[index].rotation.z = sin(heat * 0.77) * 0.14
	firelight.light_energy = 1.38 + sin(flicker_time * 8.4) * 0.13 + sin(flicker_time * 15.1) * 0.10


func _campfire() -> void:
	var stones := [Color("a69b91"), Color("b7a592"), Color("938d89")]
	for index in range(14):
		var angle := index * TAU / 14.0
		var location := Vector3(cos(angle) * 0.76, 0.17, sin(angle) * 0.76)
		var rock := ball(self, location, Vector3(0.40, 0.34, 0.39), stones[index % 3])
		rock.rotation.y = angle
	solid_box(self, Vector3(0, 0.24, 0), Vector3(1.45, 0.48, 1.45))
	cylinder(self, Vector3(0, 0.05, 0), Vector3(1.25, 0.10, 1.25), Color("635449"))
	for index in range(3):
		var log := cylinder(self, Vector3(0, 0.19 + 0.035 * index, 0), Vector3(0.14, 1.03, 0.14), WOOD)
		log.rotation = Vector3(0, index * 1.06, PI * 0.5)

	for index in range(5):
		var angle := index * TAU / 5.0
		var flame := group(self, "Flame%d" % index, Vector3(cos(angle) * 0.24, 0.22, sin(angle) * 0.24))
		var shell := ball(flame, Vector3(0, 0.24, 0), Vector3(0.28, 0.65, 0.28), Color("f67b38"))
		var core := ball(flame, Vector3(0.02, 0.24, 0), Vector3(0.17, 0.52, 0.17), Color("ffd473"))
		for mesh in [shell, core]:
			var material := StandardMaterial3D.new()
			material.albedo_color = mesh.mesh.material.albedo_color
			material.emission_enabled = true
			material.emission = material.albedo_color
			material.emission_energy_multiplier = 0.65
			mesh.material_override = material
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flames.append(flame)
	firelight = OmniLight3D.new()
	firelight.position = Vector3(0, 0.83, 0)
	firelight.light_color = Color("ffad72")
	firelight.omni_range = 4.25
	add_child(firelight)


func _gather_sticks() -> void:
	var station := activity(self, "sticks", "Gathering sticks", "gather a stick", "You gathered the sticks!", STICKS, 3, Vector3(-2.14, 0, 0.16))
	var basket := Vector3(0.71, 0.23, 0.04)
	cylinder(station, Vector3(basket.x, 0.14, basket.z), Vector3(0.62, 0.24, 0.61), Color("bb8d63"), 0.58)
	var sticks: Array[Node3D] = []
	var starts: Array[Vector3] = []
	for index in range(3):
		var stick := group(station, "Stick%d" % index, Vector3(-0.22 - index * 0.32, 0.09, -0.32 + index * 0.25))
		cylinder(stick, Vector3.ZERO, Vector3(0.073, 0.63, 0.073), WOOD).rotation.z = PI * 0.5
		cylinder(stick, Vector3(-0.14, 0.025, 0.06), Vector3(0.045, 0.23, 0.045), WOOD).rotation = Vector3(0.64, 0, PI * 0.5)
		stick.rotation.y = 0.31 * index
		sticks.append(stick)
		starts.append(stick.position)
	station.reset_props = func() -> void:
		for index in range(sticks.size()):
			sticks[index].position = starts[index]
	station.perform_step = func(index: int) -> Tween:
		var stick := sticks[index]
		var gather := station.create_tween().set_trans(Tween.TRANS_SINE)
		gather.tween_property(stick, "position:y", 0.84, 0.35)
		gather.tween_property(stick, "position", basket + Vector3(0, index * 0.05, (index - 1) * 0.11), 0.49)
		return gather


func _make_smore() -> void:
	var station := activity(self, "smore", "Making a s’more", "make the next s’more layer", "You made a yummy s’more!", SMORE, 3, Vector3(0.98, 0, -1.99))
	cylinder(station, Vector3(0, 0.24, 0), Vector3(0.68, 0.48, 0.68), WOOD)
	cylinder(station, Vector3(0, 0.49, 0), Vector3(0.82, 0.085, 0.82), Color("bc9267"))
	cylinder(station, Vector3(0, 0.541, 0), Vector3(0.60, 0.024, 0.6), CREAM)
	solid_box(station, Vector3(0, 0.26, 0), Vector3(0.70, 0.52, 0.70))
	var pieces: Array[MeshInstance3D] = []
	for index in range(3):
		var y: float = [0.586, 0.650, 0.746][index]
		var color: Color = [Color("cc9960"), Color("f9e4ca"), Color("cc9960")][index]
		var piece := box(station, Vector3(0, y, 0), Vector3(0.34, 0.052 if index != 1 else 0.104, 0.31), color)
		piece.hide()
		pieces.append(piece)
	var chocolate := box(station, Vector3(0, 0.616, 0), Vector3(0.31, 0.026, 0.26), Color("754331"))
	chocolate.hide()
	station.reset_props = func() -> void:
		for piece in pieces:
			piece.hide()
		chocolate.hide()
	station.perform_step = func(index: int) -> Tween:
		var piece := pieces[index]
		var y := piece.position.y
		piece.position.y = y + 0.50
		piece.show()
		var stack := station.create_tween().set_trans(Tween.TRANS_SINE)
		if index == 1:
			stack.tween_callback(chocolate.show)
			stack.tween_property(piece, "rotation:y", 0.22, 0.18)
		stack.tween_property(piece, "position:y", y, 0.48)
		return stack


func _seats() -> void:
	var bench := activity(self, "fireswing1", "Rocking on the bench", "sit on the rocking bench", "You rocked on the rocking bench!", BENCH, 1, Vector3(-1.15, 0, 2.48))
	var rocker := group(bench, "RockingBench", Vector3(0, 0.46, 0.17))
	_build_seat(rocker, 1.54, Color("b5865d"), 0.52)
	for side in [-1, 1]:
		var runner := ball(rocker, Vector3(side * 0.60, -0.40, 0), Vector3(0.13, 0.18, 0.94), WOOD)
		runner.rotation.x = 0.02
		box(rocker, Vector3(side * 0.60, -0.19, 0), Vector3(0.10, 0.39, 0.40), WOOD)
	_seat_animation(bench, rocker, Vector3(0, 0.07, 0), 0.16, 2.4)

	var swing := activity(self, "fireswing2", "Swaying on the chair swing", "sit on the chair swing", "You enjoyed the chair swing!", SWING, 1, Vector3(2.42, 0, -0.12))
	for side in [-1, 1]:
		for foot in [-1, 1]:
			var pole := cylinder(swing, Vector3(side * 0.76, 1.08, foot * 0.34), Vector3(0.12, 2.33, 0.12), WOOD)
			pole.rotation.x = -foot * 0.28
			solid_box(swing, Vector3(side * 0.76, 0.29, foot * 0.65), Vector3(0.19, 0.58, 0.19))
	box(swing, Vector3(0, 2.21, 0), Vector3(1.78, 0.17, 0.19), WOOD)
	var hanger := group(swing, "ChairSwing", Vector3(0, 2.13, 0))
	for side in [-1, 1]:
		cylinder(hanger, Vector3(side * 0.36, -0.75, 0), Vector3(0.05, 1.5, 0.05), ROPE)
	var chair := group(hanger, "Chair", Vector3(0, -1.52, 0))
	_build_seat(chair, 0.86, TEAL, 0.32)
	_seat_animation(swing, hanger, Vector3(0, -1.45, 0), 0.42, 2.8)

	var lounger := activity(self, "lounger", "Relaxing on the lounger", "relax on the lounger", "You relaxed on the lounger!", LOUNGER, 1, Vector3(1.86, 0, 2.52))
	var lounge := group(lounger, "LoungeChair", Vector3(0, 0.36, 0.11))
	_build_seat(lounge, 0.82, Color("cb8d88"), 0.88)
	for side in [-1, 1]:
		box(lounge, Vector3(side * 0.31, -0.18, 0.12), Vector3(0.10, 0.35, 0.52), WOOD)
	var pillow := ball(lounge, Vector3(0, 0.63, 0.35), Vector3(0.51, 0.19, 0.23), CREAM)
	pillow.rotation.x = -0.41
	_seat_animation(lounger, lounge, Vector3(0, 0.07, 0), 0.0, 2.0)


func _build_seat(parent: Node3D, width: float, color: Color, back_height: float) -> void:
	box(parent, Vector3.ZERO, Vector3(width, 0.12, 0.58), color)
	var back := box(parent, Vector3(0, back_height * 0.50, 0.30), Vector3(width, back_height, 0.11), color)
	back.rotation.x = -0.20
	for side in [-1, 1]:
		box(parent, Vector3(side * width * 0.47, 0.25, 0), Vector3(0.11, 0.11, 0.48), WOOD)


func _seat_animation(station: Activity, pivot: Node3D, offset: Vector3, sway: float, duration: float) -> void:
	station.perform_step = func(_index: int) -> Tween:
		var approach: Vector3 = player.global_position
		player.begin_activity()
		var rest := station.create_tween().set_trans(Tween.TRANS_SINE)
		rest.tween_property(player, "global_position", pivot.to_global(offset), 0.42)
		rest.tween_callback(player.sit_for_activity.bind(0.0))
		rest.tween_method(_sway_seat.bind(pivot, offset, sway), 0.0, TAU * 2.0, duration).set_trans(Tween.TRANS_LINEAR)
		rest.tween_property(player, "global_position", approach, 0.42)
		rest.tween_callback(player.end_activity)
		return rest


func _sway_seat(phase: float, pivot: Node3D, offset: Vector3, sway: float) -> void:
	pivot.rotation.x = sin(phase) * sway
	player.global_position = pivot.to_global(offset)
	player.model.rotation.x = pivot.rotation.x * 0.63
