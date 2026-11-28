extends "res://scripts/yard_props.gd"
## Keeps the existing body and animations while changing outfits and accessories.

const NAMES := ["Original", "Purple", "Princess", "Cowgirl", "Ballerina", "Ladybug", "Fairy", "Anna", "Elsa", "Doctor", "Pirate"]
const COLORS := [
	[],
	["8c54ac", "b877d7", "dd9ee8"],
	["f290b1", "fac0cd", "f4ce7d"],
	["5689a8", "d47964", "f1c29a"],
	["dd8aca", "f0ace0", "f9deed"],
	["c84747", "ee695e", "473543"],
	["84ad78", "a7cd84", "f2d9a0"],
	["4a77b4", "40666e", "c5749c"],
	["75bfd4", "a1dce7", "d4edf4"],
	["e6f0eb", "f4f1e0", "76b4a9"],
	["695481", "b8625c", "eeb967"],
]
const MESH_GROUPS := [
	["Dress"], ["Bodice", "LeftArm/Sleeve", "RightArm/Sleeve"],
	["Sash", "LeftRibbon", "RightRibbon", "RibbonKnot"],
]

var accessories: Node3D
var index := 0


func wear(selection: int) -> void:
	index = posmod(selection, NAMES.size())
	if accessories != null:
		remove_child(accessories)
		accessories.queue_free()
	accessories = group(self, "Accessories", Vector3.ZERO)
	for group_index in range(MESH_GROUPS.size()):
		var material: StandardMaterial3D
		if index != 0:
			material = StandardMaterial3D.new()
			material.albedo_color = Color(COLORS[index][group_index])
		for path: String in MESH_GROUPS[group_index]:
			var part := get_parent().get_node(path) as MeshInstance3D
			part.material_override = material
	match index:
		2:
			_crown(Color("efc274"))
		3:
			_hat(Color("9a6348"), Color("edc397"), 0.65)
		4:
			cylinder(accessories, Vector3(0, 0.73, 0.015), Vector3(0.91, 0.16, 0.65), Color("f6b7e0"), 0.77)
		5:
			for side: int in [-1, 1]:
				var wing := ball(accessories, Vector3(side * 0.18, 0.91, 0.18), Vector3(0.30, 0.43, 0.18), Color("bb393d"))
				wing.rotation.z = side * 0.21
				ball(accessories, Vector3(side * 0.2, 0.94, 0.264), Vector3.ONE * 0.09, Color("493448"))
				cylinder(accessories, Vector3(side * 0.16, 1.63, -0.10), Vector3(0.04, 0.32, 0.04), Color("493448")).rotation.z = side * -0.24
				ball(accessories, Vector3(side * 0.21, 1.80, -0.10), Vector3.ONE * 0.09, Color("db7163"))
		6:
			for side: int in [-1, 1]:
				for layer in [0, 1]:
					var wing := ball(accessories, Vector3(side * 0.248, 1.02 - layer * 0.24, 0.22), Vector3(0.33, 0.39 - layer * 0.09, 0.052), Color("f4d8a2") if layer == 0 else Color("c8d9a3"))
					wing.rotation.z = side * (0.57 - layer * 0.92)
		7:
			box(accessories, Vector3(0.0, 0.93, 0.23), Vector3(0.44, 0.58, 0.09), Color("b7679a"))
		8:
			_crown(Color("b1e2f0"))
			box(accessories, Vector3(0.0, 0.86, 0.23), Vector3(0.48, 0.67, 0.09), Color("b9dced"))
		9:
			var badge := Vector3(0.11, 1.08, -0.211)
			box(accessories, badge, Vector3(0.115, 0.10, 0.024), Color("f4eee2"))
			box(accessories, badge + Vector3.FORWARD * 0.019, Vector3(0.031, 0.077, 0.019), Color("d66767"))
			box(accessories, badge + Vector3.FORWARD * 0.022, Vector3(0.073, 0.028, 0.019), Color("d66767"))
		10:
			_hat(Color("544256"), Color("edbd6f"), 0.68)
			box(accessories, Vector3(0.13, 1.325, -0.255), Vector3(0.102, 0.077, 0.027), Color("493749"))


func _crown(color: Color) -> void:
	cylinder(accessories, Vector3(0, 1.625, -0.060), Vector3(0.40, 0.095, 0.32), color)
	for point in range(6):
		var angle := TAU * point / 6
		cylinder(accessories, Vector3(cos(angle) * 0.160, 1.735, -0.060 + sin(angle) * 0.124), Vector3(0.12, 0.17, 0.12), color, 0.04)


func _hat(color: Color, accent: Color, width: float) -> void:
	cylinder(accessories, Vector3(0, 1.57, -0.015), Vector3(width, 0.063, 0.47), color)
	cylinder(accessories, Vector3(0, 1.69, -0.015), Vector3(0.39, 0.24, 0.32), color, 0.40)
	cylinder(accessories, Vector3(0, 1.59, -0.015), Vector3(0.40, 0.052, 0.33), accent)
