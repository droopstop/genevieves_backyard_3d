extends CharacterBody3D
## Camera-relative movement and an orbit camera for mouse or controller.

const WALK_SPEED := 4.0
const RIDE_SPEED := 4.6
const ACCELERATION := 18.0
const MOUSE_SENSITIVITY := 0.0027
const STICK_LOOK_SPEED := 2.2
const MIN_PITCH := -1.05
const MAX_PITCH := -0.07
const PlayroomCharacter := preload("res://scripts/playroom_character.gd")
const Wardrobe := preload("res://scripts/genevieve_wardrobe.gd")

@onready var model: Node3D = $Model
@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm
@onready var camera: Camera3D = $CameraPivot/SpringArm/Camera3D
@onready var left_leg: Node3D = $Model/LeftLeg
@onready var right_leg: Node3D = $Model/RightLeg
@onready var left_arm: Node3D = $Model/LeftArm
@onready var right_arm: Node3D = $Model/RightArm

var walk_phase := 0.0
var animate_blowing := false
var riding := false
var performing_activity := false
var in_space := false
var in_cottage := false
var ride_can_move := false
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var wardrobe: Wardrobe
var playroom_character: PlayroomCharacter


func _ready() -> void:
	spring_arm.add_excluded_object(get_rid())
	wardrobe = Wardrobe.new()
	model.add_child(wardrobe)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("release_mouse") and not riding and not in_space and not in_cottage:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_orbit(event.screen_relative * MOUSE_SENSITIVITY)


func _physics_process(delta: float) -> void:
	var stick_look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	_orbit(stick_look * STICK_LOOK_SPEED * delta)
	if performing_activity or (riding and not ride_can_move):
		return

	var move_input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(move_input.x, 0.0, move_input.y).rotated(Vector3.UP, camera_pivot.rotation.y)
	var walk_speed := WALK_SPEED * (0.58 if animate_blowing else 1.0)
	var speed := (2.55 if in_cottage else RIDE_SPEED) if riding else walk_speed
	velocity.x = move_toward(velocity.x, direction.x * speed, ACCELERATION * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, ACCELERATION * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_and_slide()

	if direction.length_squared() > 0.01:
		var heading := atan2(-direction.x, -direction.z)
		model.rotation.y = lerp_angle(model.rotation.y, heading, 1.0 - exp(-14.0 * delta))
	if not riding:
		_animate_walk(delta)


func set_playroom_prototype(enabled: bool) -> void:
	if playroom_character == null:
		if not enabled:
			return
		playroom_character = PlayroomCharacter.new()
		playroom_character.name = "PlayroomCharacter"
		model.add_child(playroom_character)
	var dress := model.get_node("Dress") as MeshInstance3D
	var fabric := dress.get_active_material(0) as StandardMaterial3D
	playroom_character.enable(enabled, fabric.albedo_color)


func begin_ride() -> void:
	riding = true
	ride_can_move = false
	velocity = Vector3.ZERO


func pose_on_ride(seat_height: float, delta: float) -> void:
	var weight := 1.0 - exp(-10.0 * delta)
	model.position.y = seat_height
	left_leg.rotation = left_leg.rotation.lerp(Vector3(0.98, 0.0, -0.25), weight)
	right_leg.rotation = right_leg.rotation.lerp(Vector3(0.98, 0.0, 0.25), weight)
	left_arm.rotation.x = lerpf(left_arm.rotation.x, 1.06, weight)
	right_arm.rotation.x = lerpf(right_arm.rotation.x, 1.06, weight)


func end_ride() -> void:
	riding = false
	velocity = Vector3.ZERO
	model.position.y = 0.0
	left_leg.rotation = Vector3.ZERO
	right_leg.rotation = Vector3.ZERO
	left_arm.rotation = Vector3.ZERO
	right_arm.rotation = Vector3.ZERO


func begin_activity() -> void:
	performing_activity = true
	velocity = Vector3.ZERO


func sit_for_activity(heading: float) -> void:
	model.rotation.y = heading
	left_leg.rotation.x = 1.36
	right_leg.rotation.x = 1.36
	left_arm.rotation.x = 0.42
	right_arm.rotation.x = 0.42
	if playroom_character != null and playroom_character.visible:
		playroom_character.pose(-1.26, -1.26, 0.0, 0.0)


func end_activity() -> void:
	performing_activity = false
	if playroom_character != null and playroom_character.visible:
		playroom_character.reset_pose()
	model.rotation.x = 0.0
	model.position = Vector3.ZERO
	left_leg.rotation = Vector3.ZERO
	right_leg.rotation = Vector3.ZERO
	left_arm.rotation = Vector3.ZERO
	right_arm.rotation = Vector3.ZERO


func move_through_door(destination: Vector3, yaw: float) -> void:
	global_position = destination
	velocity = Vector3.ZERO
	camera_pivot.rotation.y = yaw
	model.rotation.y = yaw
	spring_arm.spring_length = 2.85 if in_cottage else 4.35
	spring_arm.rotation.x = -0.25 if in_cottage else -0.19
	camera.h_offset = 0.26 if in_cottage else 0.56
	reset_physics_interpolation()


func hang_from_branch(perch: Vector3) -> Tween:
	begin_activity()
	var horizontal := perch - global_position
	horizontal.y = 0.0
	var local_offset := to_local(global_position + horizontal)
	var reach := create_tween().set_trans(Tween.TRANS_SINE)
	reach.tween_property(model, "position", local_offset + Vector3.UP * 0.68, 0.40)
	reach.parallel().tween_property(left_arm, "rotation:x", PI, 0.40)
	reach.parallel().tween_property(right_arm, "rotation:x", PI, 0.40)
	reach.tween_interval(0.57)
	reach.tween_property(model, "position", Vector3.ZERO, 0.38)
	reach.parallel().tween_property(left_arm, "rotation:x", 0.0, 0.38)
	reach.parallel().tween_property(right_arm, "rotation:x", 0.0, 0.38)
	reach.tween_callback(end_activity)
	return reach


func twirl() -> Tween:
	begin_activity()
	var initial_yaw := model.rotation.y
	var spin := create_tween()
	spin.tween_property(left_arm, "rotation:z", -1.22, 0.14)
	spin.parallel().tween_property(right_arm, "rotation:z", 1.22, 0.14)
	spin.tween_property(model, "rotation:y", initial_yaw + TAU, 0.67).set_trans(Tween.TRANS_SINE)
	if playroom_character != null and playroom_character.visible:
		spin.parallel().tween_method(_pose_playroom_twirl, 0.0, 1.0, 0.67)
	spin.tween_property(left_arm, "rotation:z", 0.0, 0.15)
	spin.parallel().tween_property(right_arm, "rotation:z", 0.0, 0.15)
	spin.tween_callback(end_activity)
	return spin


func _pose_playroom_twirl(progress: float) -> void:
	var turn := sin(progress * PI)
	model.position.y = 0.065 * turn
	left_leg.rotation.x = 0.22 * turn
	right_leg.rotation.x = -0.12 * turn
	playroom_character.pose(-0.25 * turn, -0.13 * turn, sin(progress * TAU) * 0.6, turn)


func pet_animal(center: Vector3, stand_off: float) -> Tween:
	begin_activity()
	var direction := center - global_position
	direction.y = 0.0
	if direction.length_squared() > 0.01:
		model.rotation.y = atan2(-direction.x, -direction.z)
	var touch := create_tween().set_trans(Tween.TRANS_SINE)
	var approach := direction.normalized() * (direction.length() - stand_off)
	if direction.length() > stand_off and not test_move(global_transform, approach):
		touch.tween_property(self, "global_position", global_position + approach, 0.26)
	touch.tween_property(model, "position:y", -0.26, 0.27)
	touch.parallel().tween_property(model, "rotation:x", 0.18, 0.27)
	touch.parallel().tween_property(right_arm, "rotation:x", 1.05, 0.27)
	touch.tween_property(right_arm, "rotation:x", 0.76, 0.22)
	touch.tween_property(right_arm, "rotation:x", 1.12, 0.24)
	touch.tween_property(right_arm, "rotation:x", 0.78, 0.24)
	touch.tween_property(model, "position:y", 0.0, 0.37)
	touch.parallel().tween_property(model, "rotation:x", 0.0, 0.37)
	touch.parallel().tween_property(right_arm, "rotation:x", 0.0, 0.37)
	touch.tween_callback(end_activity)
	return touch


func mouth_position() -> Vector3:
	return model.to_global(Vector3(0.0, 1.32, -0.31))


func forward_direction() -> Vector3:
	return -model.global_basis.z


func _orbit(amount: Vector2) -> void:
	camera_pivot.rotation.y = wrapf(camera_pivot.rotation.y - amount.x, -PI, PI)
	spring_arm.rotation.x = clampf(spring_arm.rotation.x - amount.y, MIN_PITCH, MAX_PITCH)


func _animate_walk(delta: float) -> void:
	var walk_amount := clampf(Vector2(velocity.x, velocity.z).length() / WALK_SPEED, 0.0, 1.0)
	walk_phase += walk_amount * delta * 12.0
	var stride := sin(walk_phase) * walk_amount * 0.52
	var weight := 1.0 - exp(-13.0 * delta)
	model.position.y = lerpf(model.position.y, absf(stride) * 0.07, weight)
	left_leg.rotation.x = lerpf(left_leg.rotation.x, stride, weight)
	right_leg.rotation.x = lerpf(right_leg.rotation.x, -stride, weight)
	left_arm.rotation.x = lerpf(left_arm.rotation.x, -stride * 0.65, weight)
	var right_arm_target := 2.05 if animate_blowing else stride * 0.65
	right_arm.rotation.x = lerpf(right_arm.rotation.x, right_arm_target, weight)
	if playroom_character != null and playroom_character.visible:
		var left_knee := -0.77 * maxf(0.0, sin(walk_phase - 0.64)) * walk_amount
		var right_knee := -0.77 * maxf(0.0, -sin(walk_phase - 0.64)) * walk_amount
		playroom_character.pose(left_knee, right_knee, stride * 0.84, walk_amount * 0.08)
