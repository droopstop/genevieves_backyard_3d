extends "res://scripts/cottage_rooms.gd"
## The original upstairs objects and their visible results.

const Dialogue := preload("res://scripts/house_dialogue.gd")
const FAMILY_ART := preload("res://assets/house-family-art.png")
const ACTIVITY_VOICE := {
	&"makebed": [5, 6], &"story": [7, 8], &"dressup": [12, 13],
	&"dollhouse": [15, 16], &"playkitchen": [17, 18], &"drawboard": [19, 20],
	&"cozyread": [22, 23], &"puzzle": [27, 28], &"treelights": [29, 30],
	&"parentsbed": [32, 33], &"photos": [34, 35], &"vase": [39, 40],
}
const STORY_PAGES := {
	&"story": [9, 10, 11],
	&"cozyread": [24, 25, 26],
	&"photos": [36, 37, 38],
}

var room: Node3D
var seats: Dictionary[StringName, Vector3] = {}
var story_results: Dictionary[StringName, Node3D] = {}
var twinkles: Array[MeshInstance3D] = []
var tree_lit := false


func bedroom_activities() -> void:
	_bed(&"makebed", Vector3(-4.85, 0, -3.33), 2.0, BLUE)
	var book := _station(&"story", "Picture book", "read the picture book", "What a wonderful picture book!", Vector3(0, 0, -2.75))
	_table(book, Vector3(0, 0, -0.78), Vector2(1.87, 0.71), 0.82)
	_book(book, Vector3(0, 0.915, -0.75), 0.96)
	_bookmark(book, Vector3(0.13, 0.95, -0.65))
	var dresser := _station(&"dressup", "Dresser", "choose an outfit", "Your new outfit looks lovely!", Vector3(4.61, 0, -3.73))
	_dresser(dresser, Vector3(0, 0, -0.71), 2.12, CREAM)
	ball(dresser, Vector3(0.20, 1.87, -1.01), Vector3(1.43, 1.40, 0.13), TRIM)
	ball(dresser, Vector3(0.20, 1.87, -0.936), Vector3(1.26, 1.23, 0.045), Color("aab9c4"))
	for index in range(4):
		_bow(dresser, Vector3(-0.75, 1.12 + index * 0.19, -0.60), RAINBOW[index])


func playroom_activities() -> void:
	var dollhouse := _station(&"dollhouse", "Dollhouse", "play with the dollhouse", "The dolls loved your happy little house!", Vector3(-5.64, 0, -3.13))
	var doll_home := Vector3(0, 0, -1.01)
	_fixed_box(dollhouse, doll_home + Vector3(0, 0.97, -0.31), Vector3(1.74, 1.94, 0.12), ROSE)
	for side: int in [-1, 1]:
		box(dollhouse, doll_home + Vector3(side * 0.81, 1.00, 0), Vector3(0.12, 1.99, 0.75), ROSE)
		box(dollhouse, doll_home + Vector3(side * 0.47, 2.16, -0.02), Vector3(1.07, 0.13, 0.87), BLUE).rotation.z = side * -0.37
	var dolls: Array[Node3D] = []
	for floor_index in range(3):
		box(dollhouse, doll_home + Vector3(0, 0.12 + floor_index * 0.65, 0), Vector3(1.70, 0.076, 0.72), TRIM)
		box(dollhouse, doll_home + Vector3(0.47, 0.22 + floor_index * 0.65, -0.04), Vector3(0.31, 0.11, 0.36), MINT)
		var doll := group(dollhouse, "Doll", doll_home + Vector3(-0.38 + floor_index % 2 * 0.57, 0.16 + floor_index * 0.65, 0.18))
		ball(doll, Vector3(0, 0.25, 0), Vector3(0.16, 0.17, 0.15), Color("e6ac84"))
		cylinder(doll, Vector3(0, 0.10, 0), Vector3(0.20, 0.19, 0.16), RAINBOW[floor_index], 0.26)
		dolls.append(doll)
	_reveal(dollhouse, dolls)

	var lunch := _station(&"playkitchen", "Play kitchen", "cook a pretend lunch", "Your pretend lunch looks delicious!", Vector3(-2.99, 0, -3.57))
	_fixed_box(lunch, Vector3(0, 0.49, -0.91), Vector3(1.53, 0.98, 0.71), CREAM)
	box(lunch, Vector3(0, 1.00, -0.91), Vector3(1.62, 0.11, 0.75), WALNUT)
	box(lunch, Vector3(0.32, 0.51, -0.532), Vector3(0.60, 0.60, 0.084), BLUE.darkened(0.35))
	box(lunch, Vector3(0.32, 0.72, -0.478), Vector3(0.37, 0.056, 0.068), CREAM)
	for burner: int in [-1, 1]:
		cylinder(lunch, Vector3(-0.38 + burner * 0.18, 1.064, -0.98), Vector3(0.23, 0.026, 0.23), INK)
	var food := group(lunch, "PretendLunch", Vector3(0.42, 1.074, -0.81))
	cylinder(food, Vector3.ZERO, Vector3(0.55, 0.037, 0.42), CREAM)
	box(food, Vector3(-0.10, 0.075, 0), Vector3(0.25, 0.09, 0.21), GOLD)
	box(food, Vector3(-0.10, 0.12, 0), Vector3(0.25, 0.043, 0.21), SAGE)
	box(food, Vector3(-0.10, 0.15, 0), Vector3(0.25, 0.048, 0.21), GOLD)
	ball(food, Vector3(0.17, 0.10, 0.047), Vector3.ONE * 0.19, RED)
	_reveal(lunch, [food])

	var board := _station(&"drawboard", "Whiteboard", "draw a rainbow", "You drew a beautiful rainbow!", Vector3(3.10, 0, -3.76))
	box(board, Vector3(0, 1.95, -1.12), Vector3(2.66, 1.50, 0.13), WALNUT)
	box(board, Vector3(0, 1.95, -1.03), Vector3(2.49, 1.34, 0.07), Color("faf8ef"))
	box(board, Vector3(0, 1.25, -0.98), Vector3(2.51, 0.10, 0.20), TRIM)
	for index in range(6):
		box(board, Vector3(-0.43 + index * 0.15, 1.32, -0.96), Vector3(0.095, 0.043, 0.074), RAINBOW[index])
	_fixed_box(board, Vector3(0.66, 0.17, -0.72), Vector3(0.54, 0.34, 0.48), OAK)
	_reveal(board, _arches(board, Vector3(0, 1.68, -0.975), false))


func bonus_activities() -> void:
	var story := _station(&"cozyread", "Couch story", "read a story on the couch", "What a cozy story on the couch!", Vector3(-4.50, 0, -2.78))
	_bookmark(story, Vector3(-0.58, 0.77, -0.70))
	var cushions := [-5.61, -5.04, -3.93, -3.32]
	for index in range(cushions.size()):
		var x: float = cushions[index]
		_seat(StringName("sit_sofa_%d" % index), Vector3(x, 0, -2.77), Vector3(x, 0.74, -3.52), PI)
	var puzzle := _station(&"puzzle", "Rainbow puzzle", "put together the rainbow puzzle", "Every rainbow puzzle piece is in place!", Vector3(0.3, 0, -2.53))
	_table(puzzle, Vector3(0, 0, -0.73), Vector2(1.73, 1.01), 0.64)
	box(puzzle, Vector3(0, 0.726, -0.72), Vector3(1.42, 0.041, 0.63), TRIM)
	var arches := _arches(puzzle, Vector3(0, 0.756, -0.43), true)
	_reveal(puzzle, arches)
	_tree()


func parents_activities() -> void:
	_bed(&"parentsbed", Vector3(-4.99, 0, -3.16), 2.65, RED)
	var photos := _station(&"photos", "Family pictures", "look at family pictures", "So many happy family memories!", Vector3(0.00, 0, -3.90))
	_dresser(photos, Vector3(0, 0, -0.58), 2.55, WALNUT)
	for index in range(3):
		var size := 0.44 + (index % 2) * 0.13
		var at := Vector3((index - 1) * 0.79, 1.02 + size * 0.5, -0.56)
		_family_picture(photos, at, size)
	var memory := group(photos, "FamilyMemory", Vector3(0.0, 1.72, -0.59))
	_family_picture(memory, Vector3.ZERO, 0.76)
	memory.hide()
	story_results[&"photos"] = memory

	var vase := _station(&"vase", "Vase of flowers", "arrange a vase of flowers", "Your flowers look beautiful!", Vector3(3.66, 0, -3.72))
	_table(vase, Vector3(0, 0, -0.68), Vector2(0.81, 0.74), 0.77)
	cylinder(vase, Vector3(0, 1.00, -0.69), Vector3(0.28, 0.40, 0.28), MINT, 0.35)
	var blooms: Array[Node3D] = []
	for index in range(5):
		var stem := group(vase, "Flower", Vector3((index - 2) * 0.16, 1.51 - abs(index - 2) * 0.077, -0.67 + (index % 2) * 0.10))
		var stalk := cylinder(stem, Vector3(-(index - 2) * 0.068, -0.22, 0), Vector3(0.032, 0.47, 0.032), SAGE)
		stalk.rotation.z = -(index - 2) * 0.31
		_bloom(stem, Vector3.ZERO, RAINBOW[index], 0.76)
		blooms.append(stem)
	_reveal(vase, blooms)
	_bike(Vector3(5.76, 0, -2.72))


func _station(key: StringName, label: String, action: String, success: String, at: Vector3) -> Activity:
	var node := activity(room, String(key), label, action, success, null, 1, at)
	node.sign.text = label
	node.sign.position.y = 1.48
	node.sign.pixel_size = 0.0042
	node.sign.visibility_range_begin = 1.25
	node.sign.visibility_range_end = 9.0
	return node


func _seat(key: StringName, contact: Vector3, seat: Vector3, heading: float) -> void:
	var node := _station(key, "Seat", "sit down", "", contact)
	node.sign.hide()
	node.rotation.y = heading
	seats[key] = seat


func _bed(key: StringName, at: Vector3, width: float, blanket: Color) -> void:
	var label := "Genevieve's bed" if key == &"makebed" else "Mommy and Daddy's bed"
	var bed := _station(key, label, "make the bed", "The bed is neat and cozy!", at + Vector3(0, 0, 1.35))
	var frame := at - bed.position
	_fixed_box(bed, frame + Vector3(0, 0.31, 0), Vector3(width, 0.62, 2.68), CREAM if key == &"makebed" else WALNUT)
	box(bed, frame + Vector3(0, 0.66, 0), Vector3(width - 0.12, 0.24, 2.52), CREAM)
	box(bed, frame + Vector3(0, 0.90, -1.24), Vector3(width, 1.37, 0.16), CREAM if key == &"makebed" else WALNUT)
	for side: int in [-1, 1]:
		ball(bed, frame + Vector3(side * (width * 0.49), 1.19, 1.30), Vector3.ONE * 0.12, OAK)
		box(bed, frame + Vector3(side * (width * 0.49), 0.55, 1.31), Vector3(0.11, 1.20, 0.11), OAK)
	var bedding := group(bed, "Bedding", frame)
	box(bedding, Vector3(0, 0.80, 0.24), Vector3(width, 0.13, 1.69), blanket)
	box(bedding, Vector3(0, 0.75, 1.10), Vector3(width, 0.20, 0.33), blanket)
	for side: int in [-1, 1]:
		ball(bedding, Vector3(side * width * 0.218, 0.84, -0.91), Vector3(width * 0.41, 0.21, 0.49), CREAM)
	box(bedding, Vector3(0, 0.883, 0.61), Vector3(width * 0.91, 0.037, 0.44), blanket.lightened(0.32))
	_reveal(bed, [bedding])
	_seat(&"sit_childbed" if key == &"makebed" else &"sit_parentbed",
		at + Vector3(width * 0.5 + 0.49, 0, 0.62), at + Vector3(width * 0.5 - 0.24, 0.78, 0.62), -PI * 0.5)


func _dresser(parent: Node3D, at: Vector3, width: float, color: Color) -> void:
	_fixed_box(parent, at + Vector3.UP * 0.50, Vector3(width, 1.00, 0.68), color)
	box(parent, at + Vector3.UP * 1.025, Vector3(width + 0.13, 0.11, 0.75), color.lightened(0.18))
	for x: int in [-1, 1]:
		for row in range(3):
			var point := at + Vector3(x * width * 0.245, 0.23 + row * 0.27, 0.361)
			box(parent, point, Vector3(width * 0.46, 0.23, 0.050), color.lightened(0.12))
			ball(parent, point + Vector3(0, 0, 0.040), Vector3(0.094, 0.084, 0.083), GOLD)


func _book(parent: Node3D, at: Vector3, size: float) -> void:
	for side: int in [-1, 1]:
		var page := box(parent, at + Vector3(side * 0.22, 0.040, 0) * size, Vector3(0.45, 0.078, 0.57) * size, CREAM)
		page.rotation.z = side * 0.08
		for line in range(4):
			box(parent, at + Vector3(side * 0.216, 0.095, -0.102 + line * 0.075) * size, Vector3(0.29, 0.009, 0.012) * size, SAGE)
	box(parent, at, Vector3(0.94, 0.064, 0.63) * size, ROSE)


func _bookmark(station: Activity, at: Vector3) -> void:
	var mark := group(station, "FinishedBook", at)
	_book(mark, Vector3.ZERO, 0.56)
	box(mark, Vector3(0, 0.026, 0.14), Vector3(0.058, 0.040, 0.27), ROSE)
	mark.hide()
	story_results[station.activity_id] = mark


func _bow(parent: Node3D, at: Vector3, color: Color) -> void:
	for x: int in [-1, 1]:
		ball(parent, at + Vector3(x * 0.065, 0, 0), Vector3(0.17, 0.12, 0.065), color)
	ball(parent, at + Vector3(0, 0, 0.029), Vector3.ONE * 0.08, GOLD)


func _arches(parent: Node3D, origin: Vector3, wooden: bool) -> Array[Node3D]:
	var pieces: Array[Node3D] = []
	for index in range(RAINBOW.size()):
		var radius := 0.66 - index * 0.089
		var band := group(parent, "RainbowArc", origin + Vector3(0, 0, 0.075 * index if wooden else 0.0))
		for segment in range(15):
			var angle := (segment + 0.5) * PI / 15
			var position := Vector3(cos(angle), sin(angle), 0) * radius
			var size := Vector3(radius * PI / 15 + 0.022, 0.068, 0.093 if wooden else 0.013)
			box(band, position, size, RAINBOW[index]).rotation.z = angle - PI * 0.5
		pieces.append(band)
	return pieces


func _tree() -> void:
	var tree := _station(&"treelights", "Christmas tree", "make the Christmas tree twinkle", "The Christmas tree is sparkling!", Vector3(4.88, 0, -2.15))
	var center := Vector3(0, 0, -1.31)
	cylinder(tree, center + Vector3.UP * 0.31, Vector3(0.33, 0.61, 0.33), OAK)
	solid_box(tree, center + Vector3.UP * 0.49, Vector3(1.51, 0.98, 1.32))
	for tier in range(5):
		var width := 2.25 - tier * 0.35
		var stem := 0.53 + tier * 0.43
		cylinder(tree, center + Vector3.UP * stem, Vector3(width, 1.08, width * 0.85), SAGE.darkened(0.23 + (tier % 2) * 0.07), 0.02)
		for point in range(5):
			var angle := point * TAU / 5 + tier * 0.61
			var at := center + Vector3(cos(angle) * width * 0.38, stem + 0.03, sin(angle) * width * 0.31)
			ball(tree, at, Vector3.ONE * 0.15, RAINBOW[(point + tier) % RAINBOW.size()])
			var glow := ball(tree, at + Vector3(cos(angle), 0.13, sin(angle)) * 0.105, Vector3.ONE * 0.094, GOLD)
			var shine := StandardMaterial3D.new()
			shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			shine.albedo_color = CREAM if point % 2 else GOLD
			glow.material_override = shine
			glow.hide()
			twinkles.append(glow)
	ball(tree, center + Vector3.UP * 2.89, Vector3(0.27, 0.34, 0.27), GOLD)
	for index in range(3):
		var present := center + Vector3(-0.78 + 0.59 * index, 0.18, 0.76)
		box(tree, present, Vector3(0.42, 0.34, 0.40), RAINBOW[index])
		box(tree, present + Vector3.UP * 0.007, Vector3(0.13, 0.34, 0.41), CREAM)
	tree.reset_props = func() -> void:
		tree_lit = false
		for light in twinkles:
			light.hide()
	tree.perform_step = func(_step: int) -> Tween:
		var tween := tree.create_tween()
		tween.tween_interval(0.65)
		tween.tween_callback(func() -> void: tree_lit = true)
		return tween


func _bike(at: Vector3) -> void:
	var bike := group(room, "ExerciseBike", at)
	var wheel := cylinder(bike, Vector3(0.13, 0.48, 0), Vector3(0.80, 0.20, 0.80), INK)
	wheel.rotation.x = PI * 0.5
	var hub := cylinder(bike, Vector3(0.13, 0.48, 0.115), Vector3(0.49, 0.08, 0.49), RED)
	hub.rotation.x = PI * 0.5
	box(bike, Vector3(-0.18, 0.71, 0), Vector3(0.14, 1.32, 0.15), INK).rotation.z = -0.43
	box(bike, Vector3(0.39, 0.94, 0), Vector3(0.16, 0.85, 0.15), WALNUT).rotation.z = -0.25
	box(bike, Vector3(-0.38, 1.13, 0), Vector3(0.46, 0.11, 0.31), INK)
	box(bike, Vector3(0.63, 1.38, 0), Vector3(0.12, 0.11, 0.63), INK)
	solid_box(bike, Vector3(0, 0.41, 0), Vector3(1.04, 0.82, 0.51))
	_seat(&"sit_bike", at + Vector3(0, 0, 0.78), at + Vector3(-0.42, 1.10, 0), -PI * 0.5)


func _family_picture(parent: Node3D, at: Vector3, size: float) -> void:
	box(parent, at, Vector3(size, size, 0.09), WALNUT)
	var portrait := Sprite3D.new()
	portrait.texture = FAMILY_ART
	portrait.region_enabled = true
	portrait.region_rect = Rect2(0, 256, 128, 128)
	portrait.pixel_size = size / 123.0
	parent.add_child(portrait)
	portrait.position = at + Vector3(0, 0, 0.054)


func _reveal(station: Activity, pieces: Array[Node3D]) -> void:
	var reset_visuals := func() -> void:
		for piece in pieces:
			piece.hide()
	reset_visuals.call()
	station.reset_props = reset_visuals
	station.perform_step = func(_step: int) -> Tween:
		var reveal := station.create_tween().set_trans(Tween.TRANS_SINE)
		reveal.tween_interval(0.31)
		for piece in pieces:
			reveal.tween_callback(func() -> void:
				piece.scale = Vector3.ONE * 0.42
				piece.show()
			)
			reveal.tween_property(piece, "scale", Vector3.ONE, maxf(0.11, 0.95 / pieces.size()))
		return reveal
