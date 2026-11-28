extends "res://scripts/yard_props.gd"

signal changed
signal treasures_found(action: StringName, area: StringName, voice: AudioStream)

const PLACES := [&"mars", &"saturn", &"neptune"]
const DESTINATIONS := {
	&"mars": {
		"title": "Mars · Red Rock Valley", "treasure": "glowing rocks", "action": &"redrock",
		"soil": Color("915441"), "cliff": Color("b86a49"), "sky": Color("2b1a2b"),
		"gem": Color("ff835c"), "voice": preload("res://assets/outdoor-narration/redrock.mp3"),
	},
	&"saturn": {
		"title": "Saturn · Ring Field", "treasure": "sparkling rings", "action": &"rings",
		"soil": Color("6c6586"), "cliff": Color("9082a9"), "sky": Color("252441"),
		"gem": Color("ffda77"), "voice": preload("res://assets/outdoor-narration/rings.mp3"),
	},
	&"neptune": {
		"title": "Neptune · Crystal Caves", "treasure": "blue crystals", "action": &"bluecrystal",
		"soil": Color("365e87"), "cliff": Color("5873a5"), "sky": Color("121e3b"),
		"gem": Color("73eaff"), "voice": preload("res://assets/outdoor-narration/bluecrystal.mp3"),
	},
}
const PLATFORM_ORIGIN := Vector3(250, 0, 0)
const LANDING := Vector3(0, 0.04, 6.85)
const RETURN_POINT := Vector3(0, 0, 8.95)
const TREASURE_LOCATIONS := [
	Vector3(-5.9, 0.45, 5.2), Vector3(5.5, 0.45, 5.1), Vector3(-2.8, 0.45, 2.90),
	Vector3(3.4, 0.45, 2.2), Vector3(-7.2, 0.45, 0.25), Vector3(6.9, 0.45, -0.92),
	Vector3(-1.1, 0.45, -2.3), Vector3(3.6, 0.45, -4.8), Vector3(-5.45, 0.45, -5.8),
	Vector3(0.4, 0.45, -7.3),
]

@onready var player = $"../Genevieve"
@onready var world_environment: WorldEnvironment = $"../WorldEnvironment"
@onready var sun: DirectionalLight3D = $"../Sun"

var station: Activity
var destination: StringName
var trip: Node3D
var remaining: Array[MeshInstance3D] = []
var collected := 0
var free_flight := 0
var return_position: Vector3
var return_yaw: float
var yard_environment: Environment
var sun_energy: float
var sun_color: Color


func _ready() -> void:
	station = activity(self, "spacecrate", "", "open the Space Crate", "", null, 1, Vector3(8.4, 0, 4.45))
	station.sign.text = "Space Crate"
	_build_crate(station)
	yard_environment = world_environment.environment
	sun_energy = sun.light_energy
	sun_color = sun.light_color


func on_trip() -> bool:
	return is_instance_valid(trip)


func offered_destination(requested: StringName) -> StringName:
	return requested if requested in PLACES else PLACES[free_flight]


func launch(requested: StringName) -> void:
	destination = offered_destination(requested)
	if requested.is_empty():
		free_flight = (free_flight + 1) % PLACES.size()
	return_position = player.global_position
	return_yaw = player.camera_pivot.rotation.y
	collected = 0
	trip = group(self, "Planet", PLATFORM_ORIGIN)
	_build_planet()
	player.in_space = true
	player.global_position = PLATFORM_ORIGIN + LANDING
	player.velocity = Vector3.ZERO
	player.camera_pivot.rotation.y = 0.0
	player.model.rotation.y = 0.0
	changed.emit()


func return_to_yard() -> void:
	var leaving := trip
	trip = null
	remaining.clear()
	leaving.queue_free()
	world_environment.environment = yard_environment
	sun.light_energy = sun_energy
	sun.light_color = sun_color
	player.in_space = false
	player.global_position = return_position
	player.camera_pivot.rotation.y = return_yaw
	player.velocity = Vector3.ZERO
	changed.emit()


func check_treasures(delta: float) -> void:
	var player_position: Vector3 = player.global_position
	for index in range(remaining.size() - 1, -1, -1):
		var treasure := remaining[index]
		treasure.rotation.y += delta * 1.2
		var offset := treasure.global_position - player_position
		if Vector2(offset.x, offset.z).length_squared() < 0.52:
			_pop(treasure)
			remaining.remove_at(index)
			collected += 1
			changed.emit()
			if remaining.is_empty():
				var config: Dictionary = DESTINATIONS[destination]
				treasures_found.emit(config.action, destination, config.voice)


func near_return_pad() -> bool:
	var offset: Vector3 = player.global_position - (PLATFORM_ORIGIN + RETURN_POINT)
	return Vector2(offset.x, offset.z).length_squared() < 3.2


func describe(button: String) -> String:
	var config: Dictionary = DESTINATIONS[destination]
	if near_return_pad():
		return "%s  ·  %d/10\nPress %s to return to the yard." % [config.title, collected, button]
	if collected == TREASURE_LOCATIONS.size():
		return "%s  ·  10/10\nAll treasures found! Head back to the Space Crate." % config.title
	return "%s  ·  %d/10\nWalk over the %s to collect them." % [config.title, collected, config.treasure]


func _build_crate(parent: Node3D) -> void:
	var wood := Color("b57953")
	var frame := Color("e4b071")
	var blue := Color("4faaa8")
	box(parent, Vector3(0, 0.39, 0), Vector3(1.01, 0.78, 0.81), wood)
	box(parent, Vector3(0, 0.78, 0), Vector3(1.13, 0.12, 0.90), frame)
	for side in [-1, 1]:
		box(parent, Vector3(side * 0.38, 0.41, 0.42), Vector3(0.094, 0.73, 0.05), frame)
		box(parent, Vector3(side * 0.38, 0.85, 0), Vector3(0.094, 0.04, 0.83), frame)
	ball(parent, Vector3(0, 0.45, 0.45), Vector3(0.38, 0.30, 0.06), blue)
	cylinder(parent, Vector3(0.33, 1.03, 0.16), Vector3(0.037, 0.42, 0.037), frame)
	ball(parent, Vector3(0.33, 1.24, 0.16), Vector3(0.10, 0.10, 0.10), blue)
	solid_box(parent, Vector3(0, 0.40, 0), Vector3(1.00, 0.80, 0.81))


func _build_planet() -> void:
	var config: Dictionary = DESTINATIONS[destination]
	var atmosphere := Environment.new()
	atmosphere.background_mode = Environment.BG_COLOR
	atmosphere.background_color = config.sky
	atmosphere.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	atmosphere.ambient_light_color = Color("eee6ff")
	atmosphere.ambient_light_energy = 0.64
	world_environment.environment = atmosphere
	sun.light_energy = 0.59
	sun.light_color = Color("fff2f2")

	box(trip, Vector3(0, -0.35, 0), Vector3(22.0, 0.70, 22.0), config.soil)
	solid_box(trip, Vector3(0, -0.35, 0), Vector3(22.0, 0.70, 22.0))
	for side in [-1, 1]:
		solid_box(trip, Vector3(side * 10.85, 0.62, 0), Vector3(0.50, 1.28, 22.0))
		solid_box(trip, Vector3(0, 0.62, side * 10.85), Vector3(22.0, 1.28, 0.50))
		for tile in range(11):
			var long := -10 + tile * 2.0
			var width := 1.96 + sin(tile * 3.1) * 0.35
			ball(trip, Vector3(side * 10.75, 0.38, long), Vector3(1.57, width, 2.67), config.cliff)
			ball(trip, Vector3(long, 0.4, side * 10.75), Vector3(2.65, width, 1.62), config.cliff)

	var rng := RandomNumberGenerator.new()
	rng.seed = 411
	for index in range(34):
		var theta := rng.randf_range(0.0, TAU)
		var orbit := rng.randf_range(16.0, 26.0)
		var altitude := rng.randf_range(1.5, 12.0)
		var star := ball(trip, Vector3(cos(theta) * orbit, altitude, sin(theta) * orbit), Vector3.ONE * rng.randf_range(0.048, 0.15), Color("fff2cf"))
		star.material_override = _glow(Color("fff2cf"))
		star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for index in range(14):
		var x := rng.randf_range(-8.3, 8.3)
		var z := rng.randf_range(-8.9, 6.5)
		if destination == &"neptune":
			ball(trip, Vector3(x, 0.23, z), Vector3(0.47, 0.51, 0.70), Color("657bc5"))
		else:
			cylinder(trip, Vector3(x, 0.011, z), Vector3(1.16, 0.025, 0.86), config.cliff)
	_landmarks(config.cliff)
	var crate := group(trip, "ReturnCrate", RETURN_POINT)
	_build_crate(crate)
	signpost(crate, "Return to the yard", Vector3(0, 1.62, 0))
	for where in TREASURE_LOCATIONS:
		remaining.append(_treasure(where, config.gem))


func _landmarks(cliff: Color) -> void:
	match destination:
		&"mars":
			for index in range(4):
				var mesa := Vector3(-10.0 + index * 6.4, 0.75, -12.7 - index * 0.55)
				cylinder(trip, mesa, Vector3(3.1, 2.8, 2.1), cliff, 0.40)
				cylinder(trip, mesa + Vector3.UP * 1.39, Vector3(2.50, 0.31, 1.69), Color("c17654"), 0.43)
		&"saturn":
			var halo := group(trip, "Orbit", Vector3(6.2, 7.3, -22))
			halo.rotation = Vector3(0.33, -0.3, 0.25)
			for index in range(3):
				var ring := TorusMesh.new()
				ring.inner_radius = 3.7 + index * 0.66
				ring.outer_radius = ring.inner_radius + 0.10
				ring.rings = 48
				ring.ring_segments = 6
				var arc := MeshInstance3D.new()
				arc.mesh = ring
				arc.material_override = _glow(Color("af93d4"))
				arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				halo.add_child(arc)
		&"neptune":
			for side in [-1, 1]:
				for index in range(7):
					var spur := cylinder(trip, Vector3(side * (9.7 + index * 0.18), 0.86 + 0.19 * index, -6.8 + index * 0.46),
						Vector3(0.82, 1.7 + 0.38 * index, 0.78), Color("7188d0"), 0.06)
					spur.rotation.z = side * (0.10 + index * 0.025)
					spur.material_override = _glow(Color("668ace"))


func _treasure(where: Vector3, tint: Color) -> MeshInstance3D:
	var gem: MeshInstance3D
	if destination == &"saturn":
		var ring := TorusMesh.new()
		ring.inner_radius = 0.19
		ring.outer_radius = 0.28
		ring.rings = 16
		ring.ring_segments = 10
		gem = MeshInstance3D.new()
		gem.mesh = ring
		trip.add_child(gem)
		gem.position = where
		gem.rotation.x = 1.38
	elif destination == &"neptune":
		gem = cylinder(trip, where, Vector3(0.39, 0.65, 0.43), tint, 0.12)
		gem.rotation.z = 0.17
	else:
		gem = ball(trip, where, Vector3(0.59, 0.52, 0.52), tint)
		gem.rotation.z = 0.31
	gem.material_override = _glow(tint)
	return gem


func _glow(tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.emission_enabled = true
	material.emission = tint
	material.emission_energy_multiplier = 0.72
	return material


func _pop(treasure: MeshInstance3D) -> void:
	var bounce := treasure.create_tween().set_parallel()
	bounce.tween_property(treasure, "position:y", treasure.position.y + 0.63, 0.28)
	bounce.tween_property(treasure, "scale", Vector3.ZERO, 0.28)
	bounce.chain().tween_callback(treasure.queue_free)
