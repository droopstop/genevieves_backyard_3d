extends Node3D
## Small solid-color primitives shared by the outdoor activities.

const Activity := preload("res://scripts/yard_activity.gd")

var stations: Array[Activity] = []
var materials: Dictionary[Color, StandardMaterial3D] = {}


func activity(parent: Node3D, key: String, title: String, action: String, success: String, audio: AudioStream, count: int, at: Vector3) -> Activity:
	var node := Activity.new()
	node.name = key.capitalize()
	node.activity_id = StringName(key)
	node.title = title
	node.action = action
	node.success = success
	node.audio = audio
	node.step_count = count
	parent.add_child(node)
	node.position = at
	node.sign = signpost(node, action.capitalize(), Vector3(0, 1.25, 0))
	node.sign.visibility_range_end = 10.5
	stations.append(node)
	return node


func group(parent: Node3D, label: String, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = label
	parent.add_child(node)
	node.position = at
	return node


func box(parent: Node3D, at: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	return _mesh(parent, BoxMesh.new(), at, dimensions, color)


func ball(parent: Node3D, at: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 6
	return _mesh(parent, mesh, at, dimensions, color)


func cylinder(parent: Node3D, at: Vector3, dimensions: Vector3, color: Color, top := 0.5) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 16
	mesh.height = 1.0
	mesh.top_radius = top
	mesh.rings = 1
	return _mesh(parent, mesh, at, dimensions, color)


func solid_box(parent: Node3D, at: Vector3, dimensions: Vector3) -> void:
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collider.shape = shape
	body.add_child(collider)
	parent.add_child(body)
	body.position = at


func signpost(parent: Node3D, caption: String, at: Vector3) -> Label3D:
	var label := Label3D.new()
	label.name = "Sign"
	label.text = caption
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("fff7dc")
	label.outline_modulate = Color("314436")
	label.font_size = 34
	label.outline_size = 9
	label.pixel_size = 0.005
	parent.add_child(label)
	label.position = at
	return label


func _mesh(parent: Node3D, geometry: PrimitiveMesh, at: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	if not materials.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		materials[color] = material
	geometry.material = materials[color]
	var node := MeshInstance3D.new()
	node.mesh = geometry
	parent.add_child(node)
	node.position = at
	node.scale = dimensions
	return node
