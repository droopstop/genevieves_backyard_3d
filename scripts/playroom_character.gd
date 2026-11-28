extends Node3D
## The playroom character follows the same animation pivots as the original model.

# Face topology and age morphs use MakeHuman's CC0 assets, adapted for this model.
const CHARACTER := preload("res://assets/genevieve-preview.glb")
const PORTRAIT_PARTS := [
	"Head", "Hair", "HairBack", "SidePart", "Fringe", "LeftEar", "RightEar",
	"LeftEye", "RightEye", "LeftCheek", "RightCheek", "LeftRibbon", "RightRibbon",
	"Nose", "Smile", "RibbonKnot", "Collar",
]
const CLOTHING_PARTS := {
	"Bodice": "Bodice", "Sash": "Sash",
	"LeftArmSleeve": "LeftArm/Sleeve", "RightArmSleeve": "RightArm/Sleeve",
}

const SKIRT_SEGMENTS := 64
const SKIRT_ROWS := 12
const WAIST_HEIGHT := 0.845

var skirt_material := StandardMaterial3D.new()
var skirt := MeshInstance3D.new()
var knees: Array[Node3D] = []
var articulated_parts: Array[Node3D] = []
var original_parts: Array[MeshInstance3D] = []
var clothing: Dictionary[MeshInstance3D, MeshInstance3D] = {}


func _ready() -> void:
	var model := get_parent()
	var dress := model.get_node("Dress") as MeshInstance3D
	var dress_material := dress.get_active_material(0) as StandardMaterial3D
	skirt_material.albedo_color = dress_material.albedo_color
	skirt_material.roughness = 0.89
	skirt_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	skirt.mesh = _skirt_mesh()
	skirt.material_override = skirt_material
	add_child(skirt)
	skirt.position.y = WAIST_HEIGHT
	original_parts.append(dress)
	_build_character(model)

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


func _build_character(model: Node3D) -> void:
	var character := CHARACTER.instantiate() as Node3D
	add_child(character)
	for mesh_part: MeshInstance3D in character.get_children():
		var mesh := mesh_part.mesh as ArrayMesh
		for surface in mesh.get_surface_count():
			if mesh.surface_get_format(surface) & Mesh.ARRAY_FORMAT_COLOR:
				var material := mesh.surface_get_material(surface) as StandardMaterial3D
				material.vertex_color_use_as_albedo = true
	for path: String in PORTRAIT_PARTS:
		original_parts.append(model.get_node(path) as MeshInstance3D)
	for name_in_asset: String in CLOTHING_PARTS:
		var part := character.get_node(name_in_asset) as MeshInstance3D
		var source := model.get_node(CLOTHING_PARTS[name_in_asset]) as MeshInstance3D
		var fabric := StandardMaterial3D.new()
		fabric.roughness = 0.86
		part.material_override = fabric
		clothing[part] = source
		original_parts.append(source)

	for path in ["LeftArm", "RightArm"]:
		var pivot := model.get_node(path) as Node3D
		var skin := character.get_node(path + "Skin") as MeshInstance3D
		var sleeve := character.get_node(path + "Sleeve") as MeshInstance3D
		skin.reparent(pivot, false)
		sleeve.reparent(pivot, false)
		articulated_parts.append(skin)
		articulated_parts.append(sleeve)
		original_parts.append(pivot.get_node("HandAndArm") as MeshInstance3D)


func enable(value: bool, fabric: Color) -> void:
	visible = value
	for part in original_parts:
		part.visible = not value
	for part in articulated_parts:
		part.visible = value
	if value:
		var is_original := fabric.is_equal_approx(Color("eb5e87"))
		skirt_material.albedo_color = Color("c4697a") if is_original else fabric
		for part in clothing:
			var material := part.material_override as StandardMaterial3D
			var source := clothing[part].get_active_material(0) as StandardMaterial3D
			if is_original:
				material.albedo_color = Color("e0929d") if part.name == "Sash" else Color("ca7887")
			else:
				material.albedo_color = source.albedo_color
	reset_pose()


func pose(left_knee: float, right_knee: float, sway: float, flare: float) -> void:
	knees[0].rotation.x = left_knee
	knees[1].rotation.x = right_knee
	skirt.rotation.z = sway * 0.15
	skirt.scale = Vector3(1.0 + 0.26 * flare, 1.0 - 0.16 * flare, 1.0 + 0.26 * flare)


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
			var height := -drop * 0.421 + 0.009 * sin(angle * 6.0) * drop * drop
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
