extends Node3D
## The playroom character follows the same animation pivots as the original model.

# Face topology and age morphs use MakeHuman's CC0 assets, adapted for this model.
const CHARACTER := preload("res://assets/genevieve-preview.glb")
const FABRIC := preload("res://assets/playroom-cotton.png")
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
var arms: Array[Skeleton3D] = []
var skirt_rig: Skeleton3D
var shoe_mesh: Mesh
var contact_shadow: MeshInstance3D
var articulated_parts: Array[Node3D] = []
var original_parts: Array[MeshInstance3D] = []
var clothing: Dictionary[MeshInstance3D, MeshInstance3D] = {}


func _ready() -> void:
	var model := get_parent()
	var dress := model.get_node("Dress") as MeshInstance3D
	var dress_material := dress.get_active_material(0) as StandardMaterial3D
	skirt_material.albedo_color = dress_material.albedo_color
	_set_fabric(skirt_material)
	skirt_material.vertex_color_use_as_albedo = true
	skirt_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	skirt_rig = _make_rig(self, ["Waist", "Hem"], [Vector3.ZERO, Vector3.ZERO])
	skirt_rig.position.y = WAIST_HEIGHT
	skirt.mesh = _skirt_mesh()
	skirt.material_override = skirt_material
	skirt_rig.add_child(skirt)
	skirt.skeleton = NodePath("..")
	skirt.skin = skirt_rig.create_skin_from_rest_transforms()
	contact_shadow = _add_contact_shadow(model.get_parent())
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
		var new_shoe := MeshInstance3D.new()
		new_shoe.mesh = shoe_mesh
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
	var spare_shoe := character.get_node("MaryJaneShoe") as MeshInstance3D
	shoe_mesh = spare_shoe.mesh
	spare_shoe.hide()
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
		_set_fabric(fabric)
		part.material_override = fabric
		clothing[part] = source
		original_parts.append(source)

	for path in ["LeftArm", "RightArm"]:
		var pivot := model.get_node(path) as Node3D
		var skin := character.get_node(path + "Skin") as MeshInstance3D
		var sleeve := character.get_node(path + "Sleeve") as MeshInstance3D
		var rig := _make_rig(pivot, ["Shoulder", "Elbow", "Wrist"], [
			Vector3.ZERO, Vector3(0, -0.16, 0), Vector3(0, -0.111, -0.018)
		])
		arms.append(rig)
		_skin_arm(skin, rig)
		sleeve.reparent(pivot, false)
		articulated_parts.append(skin)
		articulated_parts.append(sleeve)
		original_parts.append(pivot.get_node("HandAndArm") as MeshInstance3D)


func _set_fabric(material: StandardMaterial3D) -> void:
	material.albedo_texture = FABRIC
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	material.uv1_scale = Vector3(2.5, 2.5, 1.0)
	material.roughness = 0.87


func _make_rig(parent: Node3D, names: Array[String], rest_offsets: Array[Vector3]) -> Skeleton3D:
	var rig := Skeleton3D.new()
	parent.add_child(rig)
	for index in names.size():
		rig.add_bone(names[index])
		if index > 0:
			rig.set_bone_parent(index, index - 1)
		rig.set_bone_rest(index, Transform3D(Basis.IDENTITY, rest_offsets[index]))
	rig.reset_bone_poses()
	return rig


func _skin_arm(arm: MeshInstance3D, rig: Skeleton3D) -> void:
	var source := arm.mesh as ArrayMesh
	var skinned := ArrayMesh.new()
	for surface in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface)
		var bones := PackedInt32Array()
		var weights := PackedFloat32Array()
		for vertex: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
			var elbow := 1.0 - smoothstep(-0.205, -0.132, vertex.y)
			var wrist := 1.0 - smoothstep(-0.290, -0.248, vertex.y)
			bones.append_array(PackedInt32Array([0, 1, 2, 0]))
			weights.append_array(PackedFloat32Array([1.0 - elbow, elbow - wrist, wrist, 0.0]))
		arrays[Mesh.ARRAY_BONES] = bones
		arrays[Mesh.ARRAY_WEIGHTS] = weights
		skinned.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		skinned.surface_set_material(surface, source.surface_get_material(surface))
	arm.mesh = skinned
	arm.reparent(rig, false)
	arm.skeleton = NodePath("..")
	arm.skin = rig.create_skin_from_rest_transforms()


func _add_contact_shadow(parent: Node3D) -> MeshInstance3D:
	var shadow := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(0.85, 0.73)
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	gradient.colors = PackedColorArray([Color(0.16, 0.10, 0.055, 0.43),
		Color(0.16, 0.10, 0.055, 0.23), Color(0.16, 0.10, 0.055, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_texture = texture
	plane.material = material
	shadow.mesh = plane
	parent.add_child(shadow)
	shadow.position.y = 0.031
	return shadow


func enable(value: bool, fabric: Color) -> void:
	visible = value
	contact_shadow.visible = value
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
	for index in arms.size():
		var swing := sway if index == 0 else -sway
		var elbow := 0.09 + maxf(swing, 0.0) * 0.69 + flare * 0.15
		arms[index].set_bone_pose_rotation(1, Quaternion(Vector3.RIGHT, elbow))
		arms[index].set_bone_pose_rotation(2, Quaternion(Vector3.FORWARD, -swing * 0.13))
	skirt_rig.set_bone_pose_rotation(1, Quaternion(Vector3.FORWARD, sway * 0.15))
	skirt_rig.set_bone_pose_scale(1, Vector3(1.0 + 0.34 * flare, 1.0 - 0.19 * flare, 1.0 + 0.34 * flare))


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
			var hem := drop * drop
			surface.set_bones(PackedInt32Array([0, 1, 0, 0]))
			surface.set_weights(PackedFloat32Array([1.0 - hem, hem, 0.0, 0.0]))
			surface.set_uv(Vector2(u, drop * 0.55))
			var seam := 0.10 if row == SKIRT_ROWS - 1 else 0.0
			surface.set_color(Color.WHITE.darkened(seam))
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
