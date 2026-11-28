extends "res://scripts/yard_props.gd"
## The cottage floor plan and furnishings, built in local coordinates.

const CREAM := Color("fff2dc")
const TRIM := Color("f6ddbb")
const OAK := Color("a16e52")
const MINT := Color("81b4a4")
const TEAL := Color("438579")
const ROSE := Color("d88498")
const LAVENDER := Color("a695c9")
const GOLD := Color("f5ce7d")
const INK := Color("4a4050")
const HALL_WALL := Color("e6c7a4")
const ROOMS := {
	"Living Room": Vector3(-4.65, 0, 3.65),
	"Kitchen": Vector3(4.65, 0, 3.65),
	"Bedroom": Vector3(-4.65, 0, -3.65),
	"Craft Room": Vector3(4.65, 0, -3.65),
}


func build_rooms(parent: Node3D) -> void:
	var floor_color := Color("bf8c69")
	solid_box(parent, Vector3(0, -0.16, 0), Vector3(16.4, 0.32, 14.6))
	for index in range(24):
		var color := floor_color.lightened(0.07 * (index % 3))
		box(parent, Vector3(0, -0.085, -7.015 + index * 0.61), Vector3(16.4, 0.17, 0.603), color)
	_fixed_box(parent, Vector3(0, 3.61, 0), Vector3(16.4, 0.30, 14.6), Color("f5e7d6"))

	_wall(parent, Vector3(0, 0, -7.16), Vector3(16.4, 0, 0.23), HALL_WALL)
	_wall(parent, Vector3(0, 0, 7.16), Vector3(16.4, 0, 0.23), HALL_WALL)
	for side in [-1, 1]:
		_wall(parent, Vector3(side * 8.06, 0, 0), Vector3(0.24, 0, 14.3), HALL_WALL)
		_wall(parent, Vector3(side * 4.77, 0, 0), Vector3(6.62, 0, 0.22), HALL_WALL)
		_wall(parent, Vector3(side * 1.46, 0, 0), Vector3(0.20, 0, 4.65), HALL_WALL)
		for end in [-1, 1]:
			_wall(parent, Vector3(side * 1.46, 0, end * 6.04), Vector3(0.20, 0, 2.24), HALL_WALL)
			for jamb in [-1, 1]:
				box(parent, Vector3(side * 1.46, 1.41, end * 3.62 + jamb * 1.28), Vector3(0.34, 2.82, 0.13), TRIM)
			box(parent, Vector3(side * 1.46, 2.84, end * 3.62), Vector3(0.34, 0.15, 2.68), TRIM)
			box(parent, Vector3(side * 1.46, 3.13, end * 3.62), Vector3(0.2, 0.45, 2.56), HALL_WALL)

	for room_name: String in ROOMS:
		var center: Vector3 = ROOMS[room_name]
		var side := signf(center.x)
		var gate := signpost(parent, room_name, Vector3(side * 1.15, 2.12, center.z))
		gate.pixel_size = 0.0039
		gate.visibility_range_begin = 1.65
		gate.visibility_range_end = 6.4
		_lamp(parent, center + Vector3.UP * 3.30)
	var runner := box(parent, Vector3(0, 0.015, -0.1), Vector3(1.12, 0.03, 8.6), Color("d4a78e"))
	runner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for index in range(6):
		box(parent, Vector3(0, 0.033, -3.8 + index * 1.45), Vector3(0.38, 0.008, 0.13), TRIM)
	_lamp(parent, Vector3(0, 3.30, -2.8))
	_lamp(parent, Vector3(0, 3.30, 2.8))
	_build_door(parent)
	_living_room(group(parent, "LivingRoom", ROOMS["Living Room"]))
	_kitchen(group(parent, "Kitchen", ROOMS["Kitchen"]))
	_bedroom(group(parent, "Bedroom", ROOMS["Bedroom"]))
	_craft_room(group(parent, "CraftRoom", ROOMS["Craft Room"]))


func _wall(parent: Node3D, center: Vector3, footprint: Vector3, color: Color) -> void:
	var size := footprint + Vector3.UP * 3.46
	_fixed_box(parent, center + Vector3.UP * 1.73, size, color)
	box(parent, center + Vector3.UP * 0.15, footprint + Vector3(0.035, 0.16, 0.035), TRIM)
	box(parent, center + Vector3.UP * 2.67, footprint + Vector3(0.025, 0.075, 0.025), TRIM)


func _build_door(parent: Node3D) -> void:
	# This side of the front door faces into the hall.
	box(parent, Vector3(0, 1.35, 6.99), Vector3(1.55, 2.7, 0.12), CREAM)
	box(parent, Vector3(0, 1.23, 6.91), Vector3(1.28, 2.46, 0.06), TEAL)
	box(parent, Vector3(0, 1.84, 6.87), Vector3(0.77, 0.66, 0.025), Color("9fd0e0"))
	box(parent, Vector3(0, 1.84, 6.85), Vector3(0.035, 0.66, 0.025), TEAL)
	ball(parent, Vector3(-0.42, 1.14, 6.83), Vector3.ONE * 0.13, GOLD)
	box(parent, Vector3(0, 0.02, 6.05), Vector3(1.62, 0.039, 0.71), MINT)


func _living_room(room: Node3D) -> void:
	_panel_wall(room, ROSE.lightened(0.18))
	_rug(room, Vector3(-0.42, 0, 0.06), Vector2(3.78, 2.8), ROSE)
	_fixed_box(room, Vector3(-2.33, 0.31, -0.29), Vector3(1.03, 0.62, 2.36), TEAL)
	box(room, Vector3(-2.82, 0.84, -0.29), Vector3(0.25, 0.75, 2.39), TEAL)
	for side in [-1, 1]:
		box(room, Vector3(-2.31, 0.70, -0.29 + side * 1.08), Vector3(1.05, 0.30, 0.24), TEAL)
		box(room, Vector3(-2.33, 0.65, -0.29 + side * 0.47), Vector3(0.82, 0.16, 0.86), MINT)
	var pillow := box(room, Vector3(-2.66, 0.91, -0.91), Vector3(0.23, 0.40, 0.44), GOLD)
	pillow.rotation.x = 0.22
	_fixed_box(room, Vector3(-0.93, 0.28, -0.3), Vector3(0.70, 0.56, 1.21), OAK)
	box(room, Vector3(-0.93, 0.59, -0.3), Vector3(0.78, 0.10, 1.29), TRIM)
	_window(room, Vector3(-0.38, 1.91, -3.50), PI)
	_plant(room, Vector3(-2.61, 0, 2.47))


func _kitchen(room: Node3D) -> void:
	_panel_wall(room, MINT)
	_rug(room, Vector3(1.07, 0, 0.12), Vector2(1.1, 3.35), MINT)
	for index in range(3):
		var z := -2.1 + index * 0.96
		_fixed_box(room, Vector3(2.81, 0.45, z), Vector3(0.94, 0.9, 0.94), MINT)
		box(room, Vector3(2.81, 0.94, z), Vector3(0.98, 0.095, 0.97), CREAM)
		box(room, Vector3(2.31, 0.68, z), Vector3(0.045, 0.047, 0.24), GOLD)
	_fixed_box(room, Vector3(2.77, 0.92, 1.07), Vector3(1.00, 1.84, 1.0), Color("f3b7a4"))
	box(room, Vector3(2.23, 1.25, 1.37), Vector3(0.08, 0.40, 0.07), CREAM)
	box(room, Vector3(2.23, 0.66, 1.07), Vector3(0.035, 0.04, 0.93), CREAM)
	box(room, Vector3(2.77, 1.01, -2.1), Vector3(0.56, 0.055, 0.55), TEAL)
	cylinder(room, Vector3(3.07, 1.13, -2.1), Vector3(0.062, 0.32, 0.062), TRIM)
	box(room, Vector3(2.98, 1.28, -2.1), Vector3(0.22, 0.06, 0.06), TRIM)
	_window(room, Vector3(1.23, 1.96, -3.50), PI)


func _bedroom(room: Node3D) -> void:
	_panel_wall(room, LAVENDER.lightened(0.12))
	_rug(room, Vector3(-0.15, 0, 0.35), Vector2(3.80, 3.0), LAVENDER)
	_fixed_box(room, Vector3(-1.61, 0.29, -1.60), Vector3(1.83, 0.58, 2.57), OAK)
	box(room, Vector3(-1.61, 0.54, -1.60), Vector3(1.81, 0.26, 2.50), CREAM)
	box(room, Vector3(-1.61, 0.80, -2.88), Vector3(1.89, 1.23, 0.12), OAK)
	box(room, Vector3(-1.61, 0.73, -2.43), Vector3(1.33, 0.21, 0.55), Color("fbe8f1"))
	box(room, Vector3(-1.61, 0.69, -1.23), Vector3(1.84, 0.12, 1.6), ROSE)
	for index in range(4):
		box(room, Vector3(-2.28 + index * 0.45, 0.755, -1.23), Vector3(0.078, 0.014, 1.58), Color("f4bfbc"))
	_fixed_box(room, Vector3(-2.79, 0.38, 1.38), Vector3(0.63, 0.77, 1.07), MINT)
	for index in range(3):
		box(room, Vector3(-2.45, 0.22 + index * 0.22, 1.38), Vector3(0.055, 0.052, 0.28), GOLD)
	_window(room, Vector3(1.03, 1.93, -3.44), PI)


func _craft_room(room: Node3D) -> void:
	_panel_wall(room, GOLD.lightened(0.20))
	_rug(room, Vector3(0.35, 0, 0.83), Vector2(3.9, 2.1), GOLD)
	_fixed_box(room, Vector3(2.49, 0.53, 0.33), Vector3(0.86, 1.06, 2.55), LAVENDER)
	for index in range(3):
		box(room, Vector3(2.03, 0.26 + index * 0.35, 0.33), Vector3(0.10, 0.07, 2.50), CREAM)
	for index in range(4):
		var jar_color: Color = [ROSE, GOLD, LAVENDER, TEAL][index]
		cylinder(room, Vector3(2.43, 1.20, -0.54 + index * 0.55), Vector3(0.22, 0.28, 0.22), jar_color)
		for brush in range(3):
			box(room, Vector3(2.40 + brush * 0.034, 1.41, -0.54 + index * 0.55), Vector3(0.028, 0.29, 0.028), OAK).rotation.x = (brush - 1) * 0.32
	_window(room, Vector3(-0.28, 1.93, -3.44), PI)
	_plant(room, Vector3(2.63, 0, 2.49))


func _panel_wall(room: Node3D, color: Color) -> void:
	box(room, Vector3(0, 0.63, -3.485), Vector3(6.34, 0.91, 0.045), color)
	box(room, Vector3(0, 1.11, -3.468), Vector3(6.34, 0.08, 0.08), CREAM)
	for index in range(8):
		box(room, Vector3(-2.80 + index * 0.80, 0.63, -3.453), Vector3(0.036, 0.83, 0.022), color.darkened(0.13))


func _lamp(parent: Node3D, center: Vector3) -> void:
	cylinder(parent, center + Vector3.UP * 0.075, Vector3(0.24, 0.17, 0.24), OAK)
	cylinder(parent, center - Vector3.UP * 0.09, Vector3(0.52, 0.18, 0.52), CREAM, 0.31)
	var lamp := OmniLight3D.new()
	parent.add_child(lamp)
	lamp.position = center - Vector3.UP * 0.27
	lamp.light_color = Color("ffe8c8")
	lamp.light_energy = 0.30
	lamp.omni_range = 6.0


func _rug(parent: Node3D, center: Vector3, size: Vector2, color: Color) -> void:
	box(parent, center + Vector3.UP * 0.014, Vector3(size.x, 0.028, size.y), color)
	box(parent, center + Vector3.UP * 0.029, Vector3(size.x - 0.19, 0.010, size.y - 0.19), color.lightened(0.23))
	box(parent, center + Vector3.UP * 0.035, Vector3(size.x - 0.35, 0.009, size.y - 0.35), color)


func _window(parent: Node3D, center: Vector3, yaw: float) -> void:
	var window := group(parent, "Window", center)
	window.rotation.y = yaw
	box(window, Vector3.ZERO, Vector3(1.83, 1.32, 0.11), CREAM)
	box(window, Vector3(0, 0, -0.066), Vector3(1.58, 1.07, 0.035), Color("95cbe0"))
	box(window, Vector3(0, -0.36, -0.093), Vector3(1.58, 0.35, 0.014), Color("9acb9c"))
	ball(window, Vector3(-0.49, 0.25, -0.096), Vector3(0.25, 0.25, 0.04), CREAM)
	for side in [-1, 1]:
		box(window, Vector3(side * 0.86, 0.08, -0.16), Vector3(0.30, 1.24, 0.055), ROSE)
	box(window, Vector3(0, 0, -0.13), Vector3(0.085, 1.10, 0.053), CREAM)
	box(window, Vector3(0, -0.03, -0.13), Vector3(1.61, 0.074, 0.053), CREAM)
	box(window, Vector3(0, -0.65, -0.076), Vector3(1.99, 0.12, 0.26), CREAM)


func _plant(parent: Node3D, center: Vector3) -> void:
	cylinder(parent, center + Vector3.UP * 0.22, Vector3(0.54, 0.44, 0.54), ROSE, 0.59)
	for index in range(5):
		var angle := index * TAU / 5
		var leaf := ball(parent, center + Vector3(cos(angle) * 0.16, 0.59 + index * 0.047, sin(angle) * 0.16), Vector3(0.20, 0.49, 0.15), MINT.darkened(index * 0.055))
		leaf.rotation = Vector3(0.2, -angle, 0.55)


func _fixed_box(parent: Node3D, center: Vector3, size: Vector3, color: Color) -> void:
	box(parent, center, size, color)
	solid_box(parent, center, size)
