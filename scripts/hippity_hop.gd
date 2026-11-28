extends Node3D
## Mounts Genevieve and animates the toy as she steers it around the yard.

signal finished(completed: bool)

const MOUNT_DURATION := 0.42
const SEAT_OFFSET := 0.47
const HOP_HEIGHT := 0.39
const CELEBRATION_DISTANCE := 1.2
const PlayerController := preload("res://scripts/genevieve.gd")

@onready var toy: Node3D = $Toy
@onready var sign: Label3D = $Sign

var rider: PlayerController
var approach_position: Vector3
var previous_position: Vector3
var mount_time := 0.0
var ride_distance := 0.0
var hop_phase := 0.0
var bounce_amount := 0.0


func is_riding() -> bool:
	return rider != null


func start(player: PlayerController) -> void:
	rider = player
	approach_position = rider.global_position
	mount_time = 0.0
	ride_distance = 0.0
	hop_phase = 0.0
	bounce_amount = 0.0
	sign.hide()
	rider.begin_ride()


func _physics_process(delta: float) -> void:
	if not is_riding():
		return

	if mount_time < MOUNT_DURATION:
		mount_time = minf(mount_time + delta, MOUNT_DURATION)
		var mount := smoothstep(0.0, MOUNT_DURATION, mount_time)
		var target := approach_position.lerp(global_position, mount)
		var motion := target - rider.global_position
		motion.y = 0.0
		if rider.move_and_collide(motion):
			dismount()
			return
		rider.pose_on_ride(SEAT_OFFSET * mount, delta)
		if mount_time == MOUNT_DURATION:
			previous_position = rider.global_position
			rider.ride_can_move = true
		return

	var motion := rider.global_position - previous_position
	var distance := Vector2(motion.x, motion.z).length()
	previous_position = rider.global_position
	ride_distance += distance
	var pace := clampf(distance / (delta * PlayerController.RIDE_SPEED), 0.0, 1.0)
	bounce_amount = move_toward(bounce_amount, pace, delta * 4.0)
	hop_phase = fposmod(hop_phase + delta * lerpf(1.15, 1.85, pace), 1.0)
	var arc := sin(PI * hop_phase)
	var lift := arc * HOP_HEIGHT * bounce_amount
	var squash := 1.0 + (arc * 0.20 - 0.11) * bounce_amount
	rider.pose_on_ride(SEAT_OFFSET + lift, delta)
	toy.global_position = rider.global_position + Vector3.UP * lift
	toy.rotation.y = rider.model.rotation.y
	toy.scale = Vector3(2.0 - squash, squash, 2.0 - squash)


func dismount() -> void:
	rider.end_ride()
	rider = null
	toy.position = Vector3.ZERO
	toy.rotation.y = 0.0
	toy.scale = Vector3.ONE
	sign.show()
	finished.emit(ride_distance >= CELEBRATION_DISTANCE)
