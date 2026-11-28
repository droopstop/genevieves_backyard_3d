extends "res://scripts/cottage_rooms.gd"
## A replayable house trail. The same room and prop state survives each visit.

signal changed

const CHIMES := preload("res://assets/deck-wind-chimes.wav")
const ENTRY := Vector3(0, 0.04, 5.02)
const EXIT := Vector3(0, 0, 6.58)
const REACH := 1.75
const TRAIL := {
	&"books": "Living room · Put away the books",
	&"tea": "Kitchen · Make a tea tray",
	&"toys": "Bedroom · Tidy the toys",
	&"picture": "Craft room · Make a picture",
}
const TRAIL_COLORS := [ROSE, GOLD, MINT, LAVENDER]

var inside := false
var room: Node3D
var closest: Activity
var working: Activity
var finished: Dictionary[StringName, bool] = {}
var ribbons: Array[Node3D] = []
var trail_award: Activity
var exit_sign: Label3D
var visiting_position := Vector3.ZERO
var feedback := ""
var feedback_time := 0.0


func enter() -> void:
	if room == null:
		room = group(self, "Interior", Vector3.ZERO)
		build_rooms(room)
		exit_sign = signpost(room, "Back to the yard", EXIT + Vector3(0, 2.18, 0.12))
		exit_sign.visibility_range_begin = 1.40
		exit_sign.visibility_range_end = 5.3
		_books()
		_tea()
		_toys()
		_picture()
		_trail_award()
		for station in stations:
			station.sign.visibility_range_begin = 0.96
			station.changed.connect(_activity_changed)
	room.show()
	inside = true
	closest = null
	feedback_time = 0.0
	update_visit(to_global(ENTRY), 0.0)


func leave() -> void:
	inside = false
	room.hide()
	closest = null


func update_visit(player_position: Vector3, delta: float) -> void:
	var was_near_exit := near_exit()
	var previous := closest
	var had_feedback := feedback_time > 0.0
	visiting_position = to_local(player_position)
	feedback_time = maxf(0.0, feedback_time - delta)
	closest = null
	var nearest := REACH * REACH
	for station in stations:
		if station.available:
			var offset := to_local(station.global_position) - visiting_position
			var distance := Vector2(offset.x, offset.z).length_squared()
			if distance < nearest and _can_reach(player_position, station.global_position):
				closest = station
				nearest = distance
	if previous != closest or was_near_exit != near_exit() or (had_feedback and feedback_time == 0.0):
		changed.emit()


func _can_reach(from: Vector3, to: Vector3) -> bool:
	var height := Vector3.UP * 1.13
	var ray := PhysicsRayQueryParameters3D.create(from + height, to + height, 1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func near_exit() -> bool:
	var offset := EXIT - visiting_position
	return Vector2(offset.x, offset.z).length_squared() < 1.38 * 1.38


func interact() -> void:
	if closest != null and working == null:
		working = closest
		feedback_time = 0.0
		closest.interact()


func describe(button: String) -> String:
	if working != null:
		return working.prompt(button)
	if feedback_time > 0.0:
		return feedback
	if near_exit():
		return "Press %s to go back outside." % button
	if closest != null:
		return closest.prompt(button)
	if finished.size() == TRAIL.size() and not _has_award():
		return "All four ribbons are ready! Head to the hall."
	return "Explore inside the cottage."


func checklist() -> String:
	var lines := PackedStringArray(["Cottage trail  ·  %d/%d" % [finished.size(), TRAIL.size()]])
	for key: StringName in TRAIL:
		lines.append(("%s  " % ("✓" if finished.has(key) else "○")) + TRAIL[key])
	if _has_award():
		lines.append("★  Your picture is on the wall!")
	elif finished.size() == TRAIL.size():
		lines.append("Hang the picture in the hall.")
	return "\n".join(lines)


func hint_target() -> Node3D:
	if finished.size() == TRAIL.size() and not _has_award():
		return trail_award.sign
	return null


func _has_award() -> bool:
	return trail_award != null and trail_award.step == trail_award.step_count


func _activity_changed(station: Activity, complete: bool) -> void:
	if not station.busy:
		working = null
	if complete:
		if TRAIL.has(station.activity_id) and not finished.has(station.activity_id):
			finished[station.activity_id] = true
			ribbons[TRAIL.keys().find(station.activity_id)].show()
			if finished.size() == TRAIL.size():
				trail_award.available = true
				trail_award.sign.show()
		elif station == trail_award:
			trail_award.available = false
			trail_award.sign.hide()
		feedback = station.success
		feedback_time = 2.8
	changed.emit()


func _books() -> void:
	var station := activity(room, "books", "Putting a book away", "put a book away", "The books are back on the shelf!", null, 3, Vector3(-5.05, 0, 1.36))
	station.sign.text = "Bookshelf"
	station.sign.position = Vector3(0, 1.62, -0.60)
	box(station, Vector3(0, 0.72, -0.91), Vector3(1.91, 1.45, 0.18), OAK)
	for side in [-1, 1]:
		box(station, Vector3(side * 0.89, 0.71, -0.74), Vector3(0.14, 1.42, 0.43), OAK)
	for level in [0.10, 0.55, 1.04, 1.42]:
		box(station, Vector3(0, level, -0.74), Vector3(1.87, 0.10, 0.46), TRIM)
	solid_box(station, Vector3(0, 0.71, -0.74), Vector3(1.91, 1.42, 0.41))
	for index in range(5):
		var book_color: Color = TRAIL_COLORS[index % TRAIL_COLORS.size()]
		box(station, Vector3(-0.64 + index * 0.17, 1.22, -0.71), Vector3(0.12, 0.24 + (index % 2) * 0.05, 0.28), book_color)
	var books: Array[Node3D] = []
	var homes: Array[Vector3] = []
	for index in range(3):
		var book := group(station, "Book%d" % index, Vector3(-0.52 + index * 0.52, 0.37, 0.06 + (index % 2) * 0.19))
		box(book, Vector3.ZERO, Vector3(0.32, 0.075, 0.39), TRAIL_COLORS[index])
		box(book, Vector3(0.02, -0.004, 0.015), Vector3(0.28, 0.044, 0.37), CREAM)
		box(book, Vector3(0, 0.04, 0), Vector3(0.32, 0.016, 0.39), TRAIL_COLORS[index])
		book.rotation.y = (index - 1) * 0.20
		books.append(book)
		homes.append(book.position)
	station.reset_props = func() -> void:
		for index in range(books.size()):
			books[index].position = homes[index]
			books[index].rotation = Vector3(0, (index - 1) * 0.20, 0)
	station.perform_step = func(index: int) -> Tween:
		var book := books[index]
		var slot := Vector3(-0.38 + index * 0.24, 0.76, -0.72)
		var move := _move_prop(station, book, slot)
		move.parallel().tween_property(book, "rotation", Vector3(0, 0, PI * 0.5), 0.55)
		return move


func _tea() -> void:
	var station := activity(room, "tea", "Setting up the tea tray", "add to the tea tray", "Tea for three is ready!", null, 3, Vector3(4.52, 0, 4.67))
	station.sign.text = "Tea tray"
	cylinder(station, Vector3(0, 0.82, 0), Vector3(1.65, 0.14, 1.53), OAK)
	cylinder(station, Vector3(0, 0.41, 0), Vector3(0.31, 0.82, 0.31), TEAL)
	cylinder(station, Vector3(0, 0.91, 0), Vector3(1.22, 0.06, 0.92), MINT)
	solid_box(station, Vector3(0, 0.43, 0), Vector3(1.25, 0.86, 1.20))
	var cups: Array[Node3D] = []
	for index in range(3):
		var cup := group(station, "Cup%d" % index, Vector3(-0.40 + index * 0.40, 0.94, 0.21 if index == 1 else -0.08))
		cylinder(cup, Vector3.ZERO, Vector3(0.33, 0.034, 0.33), CREAM)
		cylinder(cup, Vector3(0, 0.11, 0), Vector3(0.20, 0.18, 0.20), TRAIL_COLORS[index], 0.62)
		cylinder(cup, Vector3(0, 0.205, 0), Vector3(0.17, 0.011, 0.17), OAK)
		ball(cup, Vector3(0.106, 0.112, 0), Vector3(0.13, 0.101, 0.065), TRAIL_COLORS[index])
		cup.hide()
		cups.append(cup)
	station.reset_props = func() -> void:
		for cup in cups:
			cup.hide()
	station.perform_step = func(index: int) -> Tween:
		var cup := cups[index]
		var destination := cup.position.y
		cup.position.y += 0.42
		cup.show()
		var place := station.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		place.tween_property(cup, "position:y", destination, 0.44)
		return place


func _toys() -> void:
	var station := activity(room, "toys", "Tidying a toy", "put a toy in the basket", "The toys are tucked away!", null, 3, Vector3(-4.57, 0, -2.10))
	station.sign.text = "Toy basket"
	var basket := Vector3(-0.50, 0, 0.38)
	cylinder(station, basket + Vector3.UP * 0.21, Vector3(1.0, 0.42, 0.81), OAK, 0.62)
	cylinder(station, basket + Vector3.UP * 0.43, Vector3(1.08, 0.096, 0.86), TRIM)
	cylinder(station, basket + Vector3.UP * 0.481, Vector3(0.88, 0.016, 0.67), INK)
	var toys: Array[Node3D] = []
	var homes: Array[Vector3] = []
	for index in range(3):
		var toy := group(station, "Toy%d" % index, Vector3(0.35 + (index % 2) * 0.39, 0.17, -0.51 + index * 0.44))
		if index == 0:
			var block := box(toy, Vector3.ZERO, Vector3.ONE * 0.28, GOLD)
			block.rotation.y = 0.26
			box(toy, Vector3(0, 0.144, 0), Vector3(0.15, 0.015, 0.15), CREAM)
		elif index == 1:
			ball(toy, Vector3.ZERO, Vector3.ONE * 0.31, ROSE)
			ball(toy, Vector3.ZERO, Vector3(0.317, 0.065, 0.317), CREAM)
		else:
			ball(toy, Vector3(0, -0.035, 0), Vector3(0.33, 0.21, 0.20), LAVENDER)
			ball(toy, Vector3(0.105, 0.09, 0), Vector3(0.18, 0.18, 0.17), LAVENDER)
			ball(toy, Vector3(0.20, 0.074, 0), Vector3(0.12, 0.066, 0.10), GOLD)
			ball(toy, Vector3(0.12, 0.12, 0.077), Vector3.ONE * 0.035, INK)
		toys.append(toy)
		homes.append(toy.position)
	station.reset_props = func() -> void:
		for index in range(toys.size()):
			toys[index].position = homes[index]
	station.perform_step = func(index: int) -> Tween:
		return _move_prop(station, toys[index], basket + Vector3(-0.24 + index * 0.24, 0.48, 0.05))


func _picture() -> void:
	var station := activity(room, "picture", "Adding to the picture", "add a piece to the picture", "You made a picture of the backyard!", null, 3, Vector3(4.75, 0, -5.25))
	station.sign.text = "Picture table"
	box(station, Vector3(0, 0.82, 0), Vector3(1.84, 0.13, 1.12), TRIM)
	for x in [-0.75, 0.75]:
		for z in [-0.42, 0.42]:
			box(station, Vector3(x, 0.40, z), Vector3(0.15, 0.80, 0.15), OAK)
	solid_box(station, Vector3(0, 0.40, 0), Vector3(1.78, 0.80, 1.06))
	var art := group(station, "Picture", Vector3(0, 0.905, 0))
	var pieces := _art(art, true)
	station.reset_props = func() -> void:
		for piece in pieces:
			piece.hide()
	station.perform_step = func(index: int) -> Tween:
		var piece := pieces[index]
		piece.scale = Vector3.ONE * 0.18
		piece.show()
		var reveal := station.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		reveal.tween_property(piece, "scale", Vector3.ONE, 0.52)
		return reveal


func _trail_award() -> void:
	trail_award = activity(room, "gallery", "Hanging the picture", "hang your picture", "Cottage trail complete! Your picture is on the wall.", null, 1, Vector3(0, 0, -6.53))
	trail_award.sign.text = "Hang your picture"
	trail_award.sign.position.y = 2.03
	trail_award.sign.hide()
	trail_award.available = false
	var label := signpost(trail_award, "Cottage trail", Vector3(0, 2.48, -0.29))
	label.pixel_size = 0.0048
	label.visibility_range_begin = 1.0
	label.visibility_range_end = 10.1
	box(trail_award, Vector3(0, 1.75, -0.43), Vector3(1.46, 0.98, 0.11), OAK)
	box(trail_award, Vector3(0, 1.75, -0.36), Vector3(1.30, 0.82, 0.045), CREAM)
	for index in range(TRAIL_COLORS.size()):
		var ribbon := group(trail_award, "Ribbon%d" % index, Vector3(-0.54 + index * 0.36, 1.12, -0.34))
		var color: Color = TRAIL_COLORS[index]
		ball(trail_award, ribbon.position - Vector3(0, 0, 0.045), Vector3(0.23, 0.23, 0.05), TRIM)
		box(ribbon, Vector3(0, -0.13, 0), Vector3(0.15, 0.26, 0.05), color)
		ball(ribbon, Vector3.ZERO, Vector3(0.25, 0.25, 0.07), color)
		ribbon.hide()
		ribbons.append(ribbon)
	var picture := group(trail_award, "FinishedPicture", Vector3(0, 1.75, -0.315))
	picture.rotation.x = PI * 0.5
	_art(picture, false)
	picture.hide()
	var sound := AudioStreamPlayer3D.new()
	sound.stream = CHIMES
	sound.volume_db = -6.0
	trail_award.add_child(sound)
	trail_award.perform_step = func(_index: int) -> Tween:
		picture.scale = Vector3.ONE * 0.30
		picture.show()
		sound.play()
		var hang := trail_award.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		hang.tween_property(picture, "scale", Vector3.ONE, 0.67)
		return hang


func _art(parent: Node3D, assembling: bool) -> Array[Node3D]:
	box(parent, Vector3.ZERO, Vector3(1.19, 0.028, 0.72), Color("cae2e3"))
	var yard := group(parent, "Grass", Vector3(0, 0, 0.19))
	box(yard, Vector3(0, 0.024, 0), Vector3(1.16, 0.014, 0.31), MINT)
	var house := group(parent, "House", Vector3(-0.17, 0, 0.018))
	box(house, Vector3(0, 0.034, 0), Vector3(0.39, 0.017, 0.29), GOLD)
	box(house, Vector3(-0.09, 0.045, -0.13), Vector3(0.27, 0.015, 0.089), ROSE).rotation.y = -0.53
	box(house, Vector3(0.09, 0.045, -0.13), Vector3(0.27, 0.015, 0.089), ROSE).rotation.y = 0.53
	box(house, Vector3(0, 0.049, 0.065), Vector3(0.083, 0.012, 0.13), TEAL)
	var summer := group(parent, "Summer", Vector3(0.31, 0, -0.17))
	cylinder(summer, Vector3.ZERO + Vector3.UP * 0.041, Vector3(0.17, 0.017, 0.17), GOLD)
	box(summer, Vector3(0.055, 0.045, 0.30), Vector3(0.048, 0.013, 0.17), OAK)
	ball(summer, Vector3(0.055, 0.048, 0.22), Vector3(0.24, 0.014, 0.24), TEAL)
	var pieces: Array[Node3D] = [yard, house, summer]
	if assembling:
		for piece in pieces:
			piece.hide()
	return pieces


func _move_prop(station: Activity, prop: Node3D, destination: Vector3) -> Tween:
	var move := station.create_tween().set_trans(Tween.TRANS_SINE)
	var arc := (prop.position + destination) * 0.5 + Vector3.UP * 0.42
	move.tween_property(prop, "position", arc, 0.29)
	move.tween_property(prop, "position", destination, 0.29)
	return move
