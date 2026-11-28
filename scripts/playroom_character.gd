extends Node3D
## Playroom-only cloth and articulated legs for the existing character.

const CLOTH := preload("res://assets/playroom_cloth.gdshader")
const SKIRT_SEGMENTS := 48
const SKIRT_ROWS := 10

var skirt_material := ShaderMaterial.new()
var knees: Array[Node3D] = []
var articulated_parts: Array[Node3D] = []
var original_parts: Array[MeshInstance3D] = []


func _ready() -> void:
	var model := get_parent()
	var dress := model.get_node("Dress") as MeshInstance3D
	var dress_material := dress.get_active_material(0) as StandardMaterial3D
	skirt_material.shader = CLOTH
	skirt_material.set_shader_parameter("fabric_color", dress_material.albedo_color)
	var skirt := MeshInstance3D.new()
	skirt.mesh = _skirt_mesh()
	skirt.material_override = skirt_material
	skirt.extra_cull_margin = 0.15
	add_child(skirt)
	original_parts.append(dress)

	for path in ["LeftLeg", "RightLeg"]:
		var leg := model.get_node(path) as Node3D
		var stocking := leg.get_node("Stocking") as MeshInstance3D
		var shoe := leg.get_node("Shoe") as MeshInstance3D
		var upper := stocking.duplicate() as MeshInstance3D
		upper.position.y = -0.126
		upper.scale = Vector3(0.168, 0.31, 0.162)
		leg.add_child(upper)
		var knee := Node3D.new()
		leg.add_child(knee)
		knee.position.y = -0.258
		var calf := stocking.duplicate() as MeshInstance3D
		calf.position.y = -0.099
		calf.scale = Vector3(0.135, 0.26, 0.145)
		knee.add_child(calf)
		var new_shoe := shoe.duplicate() as MeshInstance3D
		new_shoe.position.y -= knee.position.y
		knee.add_child(new_shoe)
		knees.append(knee)
		original_parts.append(stocking)
		original_parts.append(shoe)
		# Keep the new joints under the existing activity-controlled hips.
		articulated_parts.append(upper)
		articulated_parts.append(knee)


func enable(value: bool, fabric: Color) -> void:
	visible = value
	for part in original_parts:
		part.visible = not value
	for part in articulated_parts:
		part.visible = value
	if value:
		skirt_material.set_shader_parameter("fabric_color", fabric)
	reset_pose()


func pose(left_knee: float, right_knee: float, sway: float, flare: float) -> void:
	knees[0].rotation.x = left_knee
	knees[1].rotation.x = right_knee
	skirt_material.set_shader_parameter("sway", sway)
	skirt_material.set_shader_parameter("flare", flare)


func reset_pose() -> void:
	pose(0.0, 0.0, 0.0, 0.0)


func _skirt_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in range(SKIRT_ROWS + 1):
		var drop := float(row) / SKIRT_ROWS
		for segment in range(SKIRT_SEGMENTS + 1):
			var u := float(segment) / SKIRT_SEGMENTS
			var angle := u * TAU
			var pleats := 1.0 + (0.058 * cos(angle * 12.0) + 0.022 * sin(angle * 7.0)) * drop
			var radius := lerpf(0.257, 0.414, pow(drop, 0.75)) * pleats
			var height := 0.845 - drop * 0.421 + 0.009 * sin(angle * 6.0) * drop * drop
			surface.set_uv(Vector2(u, drop))
			surface.add_vertex(Vector3(cos(angle) * radius, height, sin(angle) * radius * 0.83))
	var row_size := SKIRT_SEGMENTS + 1
	for row in range(SKIRT_ROWS):
		for segment in range(SKIRT_SEGMENTS):
			var a := row * row_size + segment
			var b := a + row_size
			for index in [a, b, a + 1, a + 1, b, b + 1]:
				surface.add_index(index)
	surface.generate_normals()
	return surface.commit()
