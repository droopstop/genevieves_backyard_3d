extends "res://scripts/yard_props.gd"

const SLIDE_NARRATION := preload("res://assets/outdoor-narration/slide.mp3")
const SWING_NARRATION := preload("res://assets/outdoor-narration/swing.mp3")
const CLUBHOUSE_NARRATION := preload("res://assets/outdoor-narration/clubhouse.mp3")
const WOOD := Color("ab734d")
const PAINT := Color("508e83")
const ROPE := Color("e3c18c")

@onready var player = $"../Genevieve"


func _ready() -> void:
	_slide()
	_swing()
	_clubhouse()


func _slide() -> void:
	var slide := activity(self, "slide", "Climbing up to the slide", "climb and slide", "You went down the slide!", SLIDE_NARRATION, 1, Vector3(6.2, 0, -6.9))
	signpost(slide, "Playset", Vector3(-0.5, 2.55, -0.1))
	for index in range(5):
		var t := index / 4.0
		box(slide, Vector3(-0.10 + t * 0.95, 0.17 + t * 1.55, -1.06), Vector3(0.40, 0.13, 0.68), WOOD)
	slide.perform_step = func(_index: int) -> Tween:
		player.begin_activity()
		var sequence := slide.create_tween().set_trans(Tween.TRANS_SINE)
		sequence.tween_property(player, "global_position", Vector3(5.95, 0.04, -7.95), 0.36)
		sequence.tween_property(player, "global_position", Vector3(6.98, 1.88, -7.95), 0.83)
		sequence.tween_property(player, "global_position", Vector3(7.35, 1.76, -6.88), 0.34)
		sequence.tween_callback(player.sit_for_activity.bind(PI))
		sequence.tween_property(player, "global_position", Vector3(7.35, 0.16, -4.35), 0.86).set_ease(Tween.EASE_IN)
		sequence.tween_property(player, "global_position", Vector3(7.35, 0.04, -3.95), 0.22)
		sequence.tween_callback(player.end_activity)
		return sequence


func _swing() -> void:
	var swing := activity(self, "swing", "Swinging high", "get on the swing", "You swung so high!", SWING_NARRATION, 1, Vector3(7.2, 0, 0.7))
	var frame := group(swing, "SwingFrame", Vector3(0, 0, -0.75))
	for side in [-1, 1]:
		for foot in [-1, 1]:
			var pole := cylinder(frame, Vector3(side * 1.04, 1.27, foot * 0.51), Vector3(0.18, 2.75, 0.18), WOOD)
			pole.rotation.x = -foot * 0.35
			solid_box(frame, Vector3(side * 1.04, 0.38, foot * 0.82), Vector3(0.25, 0.76, 0.25))
	box(frame, Vector3(0, 2.59, 0), Vector3(2.55, 0.20, 0.23), PAINT)
	var pivot := group(frame, "SeatPivot", Vector3(0, 2.48, 0))
	for side in [-1, 1]:
		cylinder(pivot, Vector3(side * 0.34, -0.92, 0), Vector3(0.053, 1.84, 0.053), ROPE)
	box(pivot, Vector3(0, -1.85, 0), Vector3(0.85, 0.11, 0.48), PAINT)
	swing.perform_step = func(_index: int) -> Tween:
		player.begin_activity()
		var ground: Vector3 = swing.global_position + Vector3(0, 0.04, 0.22)
		var ride := swing.create_tween().set_trans(Tween.TRANS_SINE)
		ride.tween_property(player, "global_position", pivot.to_global(Vector3(0, -1.79, 0)), 0.40)
		ride.tween_callback(player.sit_for_activity.bind(PI))
		ride.tween_method(_rock_swing.bind(pivot), 0.0, TAU * 2.0, 2.50).set_trans(Tween.TRANS_LINEAR)
		ride.tween_property(player, "global_position", ground, 0.33)
		ride.tween_callback(player.end_activity)
		return ride


func _rock_swing(phase: float, pivot: Node3D) -> void:
	pivot.rotation.x = sin(phase) * 0.49
	player.global_position = pivot.to_global(Vector3(0, -1.79, 0))
	player.model.rotation.x = pivot.rotation.x * 0.55


func _clubhouse() -> void:
	var clubhouse := activity(self, "clubhouse", "Visiting the clubhouse", "explore the clubhouse", "You explored the clubhouse!", CLUBHOUSE_NARRATION, 1, Vector3(-5.5, 0, 6.8))
	clubhouse.sign.position = Vector3(0, 2.6, -0.65)
	clubhouse.sign.text = "Clubhouse"
	var frame := group(clubhouse, "Playhouse", Vector3(0, 0, -1.12))
	box(frame, Vector3(0, 0.05, 0), Vector3(2.72, 0.1, 2.15), Color("dab585"))
	box(frame, Vector3(0, 0.92, -0.96), Vector3(2.66, 1.84, 0.18), PAINT)
	solid_box(frame, Vector3(0, 0.92, -0.96), Vector3(2.66, 1.84, 0.18))
	for side in [-1, 1]:
		box(frame, Vector3(side * 1.23, 0.45, 0), Vector3(0.17, 0.90, 1.85), PAINT)
		solid_box(frame, Vector3(side * 1.23, 0.45, 0), Vector3(0.17, 0.90, 1.85))
		box(frame, Vector3(side * 1.24, 1.19, 0.86), Vector3(0.17, 2.27, 0.17), WOOD)
		box(frame, Vector3(side * 0.73, 2.28, 0), Vector3(1.64, 0.13, 2.39), Color("b87055")).rotation.z = -side * 0.39
	var lantern := ball(frame, Vector3(0.85, 1.55, -0.61), Vector3(0.18, 0.23, 0.18), Color("f7c764"))
	var light := OmniLight3D.new()
	frame.add_child(light)
	light.position = lantern.position
	light.light_color = Color("ffda95")
	light.omni_range = 2.35
	light.light_energy = 0.0
	clubhouse.reset_props = func() -> void: light.light_energy = 0.0
	clubhouse.perform_step = func(_index: int) -> Tween:
		player.begin_activity()
		var approach: Vector3 = player.global_position
		var visit := clubhouse.create_tween().set_trans(Tween.TRANS_SINE)
		visit.tween_property(player, "global_position", frame.to_global(Vector3(0, 0.13, 0.45)), 0.55)
		visit.tween_property(light, "light_energy", 1.9, 0.46)
		visit.tween_interval(0.56)
		visit.tween_property(player, "global_position", approach, 0.56)
		visit.tween_callback(player.end_activity)
		return visit
