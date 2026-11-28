extends "res://scripts/yard_props.gd"
## Walkable 3D rooms based on the Roku house's layouts and furnishings.

const PLAYROOM_WINDOW := preload("res://assets/playroom-window.png")
const PLAYROOM_SURFACES := preload("res://assets/playroom_surfaces.gdshader")

const CREAM := Color("fff1d4")
const TRIM := Color("efcd9c")
const OAK := Color("a67245")
const WALNUT := Color("634331")
const SAGE := Color("8b9971")
const MINT := Color("82b4a1")
const ROSE := Color("da879c")
const LAVENDER := Color("b991bd")
const GOLD := Color("f1cc77")
const BLUE := Color("7eafd0")
const RED := Color("ab4640")
const INK := Color("453642")
const RAINBOW := [Color("e97577"), Color("eaa669"), GOLD, Color("82b980"), BLUE, LAVENDER]
const ROOM_KEYS := [&"bedroom", &"playroom", &"bonusroom", &"parentsroom"]
const ROOM_NAMES := {
	&"house": "Inside the house",
	&"upstairs": "Upstairs landing",
	&"bedroom": "Genevieve's bedroom",
	&"playroom": "Genevieve's playroom",
	&"bonusroom": "The bonus room",
	&"parentsroom": "Mommy and Daddy's room",
}
const DOORS := [LAVENDER, GOLD, SAGE, OAK]
const ROOM_PAINT := {
	&"house": Color("e9ca98"),
	&"upstairs": Color("e9ca98"),
	&"bedroom": Color("bf9fbe"),
	&"playroom": Color("d5ab69"),
	&"bonusroom": Color("dfbf9b"),
	&"parentsroom": Color("c3a086"),
}
const EXIT := Vector3(0, 0, 4.53)
const ROOM_EXIT := Vector3(6.53, 0, 3.37)
const STAIRS_UP := Vector3(-5.67, 0, 0.78)
const STAIRS_DOWN := Vector3(5.64, 0, 2.65)

var playroom_surfaces: Array[ShaderMaterial] = []


func build_shell(parent: Node3D, area: StringName) -> void:
	var paint: Color = ROOM_PAINT[area]
	var width := 14.6
	var depth := 10.4
	if area == &"upstairs":
		solid_box(parent, Vector3(0, -0.16, -0.78), Vector3(width, 0.32, 8.84))
		solid_box(parent, Vector3(-1.225, -0.16, 4.42), Vector3(12.15, 0.32, 1.56))
		solid_box(parent, Vector3(6.84, -0.16, 4.42), Vector3(0.92, 0.32, 1.56))
	else:
		solid_box(parent, Vector3(0, -0.16, 0), Vector3(width, 0.32, depth))
	if area in [&"house", &"upstairs"]:
		for index in range(20):
			var color := Color("bd885a").lightened(0.07 * (index % 3))
			var z := -4.94 + index * 0.52
			if area == &"upstairs" and index >= 17:
				box(parent, Vector3(-1.225, -0.085, z), Vector3(12.15, 0.17, 0.514), color)
				box(parent, Vector3(6.84, -0.085, z), Vector3(0.92, 0.17, 0.514), color)
			else:
				box(parent, Vector3(0, -0.085, z), Vector3(width, 0.17, 0.514), color)
	else:
		var floor_mesh := box(parent, Vector3(0, -0.10, 0), Vector3(width, 0.20, depth), Color("c5a47e"))
		if area == &"playroom":
			floor_mesh.material_override = _playroom_surface(parent, Color("ac7c50"), false)
	_fixed_box(parent, Vector3(0, 3.79, 0), Vector3(width, 0.26, depth), Color("f3dfc2"))
	_wall(parent, Vector3(0, 0, -5.10), Vector3(width, 0, 0.20), paint)
	_wall(parent, Vector3(0, 0, 5.10), Vector3(width, 0, 0.20), paint)
	for side: int in [-1, 1]:
		var color := RED if area == &"parentsroom" and side == -1 else paint
		_wall(parent, Vector3(side * 7.21, 0, 0), Vector3(0.18, 0, depth), color)
	_lamp(parent, Vector3(0, 3.49, -0.65), 8.1)


func build_living(parent: Node3D) -> void:
	_round_rug(parent, Vector3(0.10, 0, 0.25), Vector2(7.4, 4.3), TRIM)
	_window(parent, Vector3(-0.9, 2.11, -4.92), 3.8, CREAM)
	_sofa(parent, Vector3(-0.9, 0, -3.68), 3.42, CREAM, SAGE)
	_plant(parent, Vector3(1.43, 0, -4.18))
	_plant(parent, Vector3(-3.46, 0, -4.22))
	_frame(parent, Vector3(3.38, 2.65, -4.92), Vector2(0.94, 0.74))
	_frame(parent, Vector3(4.53, 2.88, -4.92), Vector2(0.53, 0.49))
	_frame(parent, Vector3(4.49, 2.17, -4.92), Vector2(0.61, 0.53))
	_stairs(parent, Vector3(-5.66, 0, -0.28), false)
	_door(parent, EXIT + Vector3(0, 0, 0.34), SAGE, PI)
	_caption(parent, "Exit to the yard", EXIT + Vector3(0, 2.47, 0))
	var side_table := Vector3(6.18, 0, -3.97)
	_table(parent, side_table, Vector2(1.05, 0.76), 0.91)
	_lamp(parent, side_table + Vector3.UP * 1.67, 3.3)


func build_landing(parent: Node3D) -> void:
	_round_rug(parent, Vector3(-0.25, 0, -1.66), Vector2(11.4, 2.4), TRIM)
	for index in range(ROOM_KEYS.size()):
		var x := door_x(index)
		_door(parent, Vector3(x, 0, -4.92), DOORS[index])
		_caption(parent, ROOM_NAMES[ROOM_KEYS[index]], Vector3(x, 2.48, -4.53))
		if index + 1 < ROOM_KEYS.size():
			_frame(parent, Vector3(x + 1.49, 1.80, -4.91), Vector2(0.70, 0.59))
			_lamp(parent, Vector3(x + 1.49, 2.78, -4.76), 2.3)
	_stairs(parent, Vector3(5.64, 0, 3.68), true)
	for side: int in [-1, 1]:
		var x := 5.63 + side * 0.76
		solid_box(parent, Vector3(x, 0.44, 4.41), Vector3(0.12, 0.88, 1.52))
		box(parent, Vector3(x, 0.92, 4.41), Vector3(0.15, 0.13, 1.55), OAK)
		for post in range(4):
			box(parent, Vector3(x, 0.47, 3.70 + post * 0.47), Vector3(0.086, 0.87, 0.075), CREAM)
	_caption(parent, "Downstairs to Pops", STAIRS_DOWN + Vector3.UP * 1.77)
	_plant(parent, Vector3(-6.08, 0, -2.49))


func build_bedroom(parent: Node3D) -> void:
	_window(parent, Vector3(-0.02, 2.17, -4.92), 3.05, GOLD)
	_round_rug(parent, Vector3(-2.9, 0, -0.65), Vector2(3.6, 2.8), LAVENDER)
	for index in range(8):
		var flower := Vector3(-6.65 + index * 0.42, 2.83 + sin(index * 0.65) * 0.31, -4.95)
		_bloom(parent, flower, ROSE.lightened(0.23), 0.87)
	_plant(parent, Vector3(5.5, 0, -4.12))
	_room_exit(parent, LAVENDER)


func build_playroom(parent: Node3D) -> void:
	_window(parent, Vector3(-0.25, 2.14, -4.92), 2.75, CREAM, PLAYROOM_WINDOW)
	_table(parent, Vector3(0.2, 0, -1.92), Vector2(2.30, 1.07), 0.72)
	_chair(parent, Vector3(-0.46, 0, -0.89), 0.53, TRIM)
	_chair(parent, Vector3(0.86, 0, -0.89), 0.53, TRIM)
	var rug := cylinder(parent, Vector3(-1.2, 0.018, 0.0), Vector3(5.0, 0.036, 2.35), GOLD)
	rug.material_override = _playroom_surface(parent, Color("be9857"), true)
	var daylight := OmniLight3D.new()
	parent.add_child(daylight)
	daylight.position = Vector3(-0.25, 2.33, -4.29)
	daylight.light_color = Color("fff2db")
	daylight.light_energy = 0.78
	daylight.omni_range = 8.4
	daylight.omni_attenuation = 1.5
	_room_exit(parent, GOLD)


func _playroom_surface(parent: Node3D, color: Color, woven: bool) -> ShaderMaterial:
	var surface := ShaderMaterial.new()
	surface.shader = PLAYROOM_SURFACES
	surface.set_shader_parameter("room_origin", parent.global_position)
	surface.set_shader_parameter("base_color", color)
	surface.set_shader_parameter("woven", woven)
	playroom_surfaces.append(surface)
	return surface


func build_bonusroom(parent: Node3D) -> void:
	_window(parent, Vector3(0.0, 2.11, -4.92), 3.7, CREAM)
	_sofa(parent, Vector3(-4.42, 0, -3.70), 3.7, OAK.darkened(0.24), MINT)
	_frame(parent, Vector3(-4.5, 2.57, -4.94), Vector2(2.58, 1.03))
	_round_rug(parent, Vector3(4.82, 0, -3.35), Vector2(3.65, 2.75), BLUE.darkened(0.31))
	_room_exit(parent, SAGE)


func build_parentsroom(parent: Node3D) -> void:
	_window(parent, Vector3(-1.98, 2.05, -4.92), 2.12, GOLD)
	_window(parent, Vector3(2.19, 2.05, -4.92), 1.63, GOLD)
	_plant(parent, Vector3(-0.75, 0, -4.25))
	_room_exit(parent, OAK)


func door_x(index: int) -> float:
	return -4.5 + index * 3.0


func _room_exit(parent: Node3D, color: Color) -> void:
	var door := group(parent, "HallDoor", ROOM_EXIT + Vector3(0.50, 0, 0))
	door.rotation.y = -PI * 0.5
	_door(door, Vector3.ZERO, color)
	_caption(parent, "Back to the hall", ROOM_EXIT + Vector3.UP * 2.40)


func _door(parent: Node3D, location: Vector3, color: Color, yaw := 0.0) -> void:
	var door := group(parent, "Door", location)
	door.rotation.y = yaw
	box(door, Vector3(0, 1.20, 0), Vector3(1.68, 2.42, 0.16), OAK)
	box(door, Vector3(0, 1.16, 0.09), Vector3(1.38, 2.30, 0.10), color)
	for side: int in [-1, 1]:
		for row in [0.57, 1.61]:
			box(door, Vector3(side * 0.33, row, 0.146), Vector3(0.49, 0.71, 0.024), color.lightened(0.17))
	ball(door, Vector3(0.47, 1.06, 0.19), Vector3.ONE * 0.14, GOLD)


func _stairs(parent: Node3D, at: Vector3, descending: bool) -> void:
	var stairs := group(parent, "Staircase", at)
	for index in range(10):
		var height := (index + 1) * (0.13 if descending else 0.24)
		var z := -index * 0.37
		if descending:
			box(stairs, Vector3(0, -height - 0.03, -z), Vector3(1.46, 0.065, 0.41), OAK.darkened(index * 0.055))
		else:
			_fixed_box(stairs, Vector3(0, height * 0.5, z), Vector3(1.49, height, 0.38), TRIM)
			box(stairs, Vector3(0, height, z - 0.011), Vector3(1.64, 0.085, 0.40), OAK)
		var rail_height := 0.82 if descending else 0.75 + height
		cylinder(stairs, Vector3(0.74, rail_height * 0.5, -z if descending else z), Vector3(0.07, rail_height, 0.07), CREAM)
	var rail := box(stairs, Vector3(0.74, 0.89 if descending else 1.97, 1.34 if descending else -1.64), Vector3(0.15, 0.12, 2.76 if descending else 4.00), OAK)
	if not descending:
		rail.rotation.x = 0.56


func _wall(parent: Node3D, center: Vector3, footprint: Vector3, color: Color) -> void:
	var size := footprint + Vector3.UP * 3.67
	_fixed_box(parent, center + Vector3.UP * 1.835, size, color)
	box(parent, center + Vector3.UP * 0.15, footprint + Vector3(0.035, 0.16, 0.035), SAGE)
	box(parent, center + Vector3.UP * 3.47, footprint + Vector3(0.055, 0.085, 0.055), TRIM)


func _window(parent: Node3D, center: Vector3, width: float, curtain: Color, view: Texture2D = null) -> void:
	box(parent, center, Vector3(width, 1.51, 0.13), SAGE)
	if view != null:
		var glass := MeshInstance3D.new()
		var pane := QuadMesh.new()
		pane.size = Vector2(width - 0.21, 1.30)
		var image_material := StandardMaterial3D.new()
		image_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		image_material.albedo_texture = view
		image_material.albedo_color = Color("f7edda")
		glass.mesh = pane
		glass.material_override = image_material
		parent.add_child(glass)
		glass.position = center + Vector3.BACK * 0.105
	else:
		box(parent, center + Vector3.BACK * 0.076, Vector3(width - 0.21, 1.30, 0.05), Color("a4d3da"))
		box(parent, center + Vector3(0, -0.45, 0.112), Vector3(width - 0.22, 0.40, 0.018), Color("9bc191"))
		for index in range(8):
			var x := -width * 0.36 + index * width * 0.102
			ball(parent, center + Vector3(x, -0.35 + cos(index * 2.9) * 0.12, 0.139), Vector3(0.36, 0.38, 0.034), SAGE.lightened((index % 3) * 0.125))
	for column: int in [-1, 0, 1]:
		box(parent, center + Vector3(column * width * 0.24, 0, 0.17), Vector3(0.062, 1.35, 0.073), CREAM)
	box(parent, center + Vector3(0, -0.04, 0.17), Vector3(width - 0.17, 0.063, 0.075), CREAM)
	box(parent, center + Vector3(0, -0.78, 0.14), Vector3(width + 0.16, 0.11, 0.29), TRIM)
	for side: int in [-1, 1]:
		for fold in range(5):
			var x := side * (width * 0.51 - 0.08 + fold * 0.077)
			box(parent, center + Vector3(x, -0.29, 0.23 + (fold % 2) * 0.026), Vector3(0.088, 2.16, 0.098), curtain.lightened((fold % 2) * 0.16))


func _sofa(parent: Node3D, at: Vector3, width: float, fabric: Color, pillow: Color) -> void:
	_fixed_box(parent, at + Vector3(0, 0.31, 0), Vector3(width, 0.62, 1.12), fabric)
	box(parent, at + Vector3(0, 0.95, -0.47), Vector3(width, 0.81, 0.26), fabric)
	for side: int in [-1, 1]:
		ball(parent, at + Vector3(side * width * 0.44, 0.71, 0.0), Vector3(0.34, 0.40, 1.12), fabric)
		var cushion := box(parent, at + Vector3(side * width * 0.28, 0.96, -0.23), Vector3(0.45, 0.43, 0.18), pillow)
		cushion.rotation.z = side * 0.22
	for index in range(3):
		box(parent, at + Vector3((index - 1) * width * 0.28, 0.66, 0.07), Vector3(width * 0.26, 0.16, 0.81), fabric.lightened(0.12))


func _table(parent: Node3D, at: Vector3, dimensions: Vector2, height: float) -> void:
	box(parent, at + Vector3.UP * height, Vector3(dimensions.x, 0.13, dimensions.y), OAK)
	for side: int in [-1, 1]:
		for end: int in [-1, 1]:
			var foot := Vector3(side * dimensions.x * 0.38, height * 0.5, end * dimensions.y * 0.36)
			box(parent, at + foot, Vector3(0.12, height, 0.12), WALNUT)
	solid_box(parent, at + Vector3.UP * height * 0.5, Vector3(dimensions.x, height + 0.06, dimensions.y))


func _chair(parent: Node3D, at: Vector3, seat_height: float, color: Color) -> void:
	solid_box(parent, at + Vector3.UP * (seat_height * 0.5), Vector3(0.55, seat_height, 0.55))
	box(parent, at + Vector3(0, seat_height + 0.035, 0), Vector3(0.63, 0.095, 0.64), color)
	for side: float in [-1.0, 1.0]:
		var x := 0.237 * side
		box(parent, at + Vector3(x, seat_height * 0.5, 0.235), Vector3(0.088, seat_height, 0.088), OAK)
		box(parent, at + Vector3(x, (seat_height + 0.56) * 0.5, -0.237), Vector3(0.088, seat_height + 0.56, 0.088), OAK)
	for height in [0.27, 0.49]:
		box(parent, at + Vector3(0, seat_height + height, -0.237), Vector3(0.50, 0.11, 0.072), color)


func _frame(parent: Node3D, at: Vector3, size: Vector2) -> void:
	box(parent, at, Vector3(size.x, size.y, 0.095), WALNUT)
	box(parent, at + Vector3(0, 0, 0.054), Vector3(size.x * 0.87, size.y * 0.83, 0.025), CREAM)
	box(parent, at + Vector3(0, 0, 0.07), Vector3(size.x * 0.78, size.y * 0.73, 0.025), BLUE)
	for index in range(4):
		ball(parent, at + Vector3(size.x * (-0.25 + index * 0.16), -size.y * 0.16, 0.086), Vector3(size.x * 0.35, size.y * (0.24 + index % 2 * 0.17), 0.019), SAGE.lightened(index * 0.11))


func _round_rug(parent: Node3D, at: Vector3, size: Vector2, color: Color) -> void:
	for index in range(4):
		var detail := color.lightened(0.17) if index % 2 else color
		var factor := 1.0 - index * 0.071
		cylinder(parent, at + Vector3.UP * (0.014 + index * 0.007), Vector3(size.x * factor, 0.028, size.y * factor), detail)


func _plant(parent: Node3D, at: Vector3) -> void:
	cylinder(parent, at + Vector3.UP * 0.23, Vector3(0.52, 0.46, 0.52), OAK, 0.59)
	for index in range(6):
		var angle := index * TAU / 6
		var leaf := ball(parent, at + Vector3(cos(angle) * 0.16, 0.59 + index * 0.053, sin(angle) * 0.16), Vector3(0.18, 0.50, 0.18), SAGE.lightened(index * 0.038))
		leaf.rotation = Vector3(0.20, -angle, 0.56)


func _bloom(parent: Node3D, at: Vector3, color: Color, size := 1.0) -> void:
	for index in range(5):
		var angle := index * TAU / 5
		var offset := Vector3(cos(angle), sin(angle), 0) * 0.105 * size
		ball(parent, at + offset, Vector3(0.17, 0.14, 0.09) * size, color)
	ball(parent, at + Vector3(0, 0, 0.045), Vector3(0.11, 0.10, 0.075) * size, GOLD)


func _lamp(parent: Node3D, at: Vector3, reach: float) -> void:
	cylinder(parent, at + Vector3.UP * 0.077, Vector3(0.22, 0.16, 0.22), WALNUT)
	cylinder(parent, at - Vector3.UP * 0.09, Vector3(0.50, 0.20, 0.50), CREAM, 0.34)
	var lamp := OmniLight3D.new()
	parent.add_child(lamp)
	lamp.position = at - Vector3.UP * 0.24
	lamp.light_color = Color("ffe8c8")
	lamp.light_energy = 0.32
	lamp.omni_range = reach


func _caption(parent: Node3D, words: String, at: Vector3) -> void:
	var label := signpost(parent, words, at)
	label.pixel_size = 0.0045
	label.visibility_range_begin = 1.55
	label.visibility_range_end = 13.0


func _fixed_box(parent: Node3D, center: Vector3, size: Vector3, color: Color) -> void:
	box(parent, center, size, color)
	solid_box(parent, center, size)
