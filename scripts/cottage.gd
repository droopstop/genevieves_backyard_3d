extends "res://scripts/cottage_activities.gd"
## The Roku house's living room, upstairs landing, and four rooms.

signal changed
signal exit_requested
signal pops_requested
signal announcing

const Wardrobe := preload("res://scripts/genevieve_wardrobe.gd")
const INTRO := {&"house": 2, &"upstairs": 3, &"bedroom": 4, &"playroom": 14, &"bonusroom": 21, &"parentsroom": 31}
const ENTRY := Vector3(0, 0.04, 2.80)
const CONTACT := 0.84
const REACH := 1.69
const PONY_PARKING := Vector3(-2.75, 0, 1.50)

@onready var player = $"../Genevieve"
@onready var voice: AudioStreamPlayer = $HouseVoice

var inside := false
var area: StringName
var closest: Activity
var working: Activity
var last_contact: Activity
var traveling := false
var pops: Activity
var navigation: Dictionary[StringName, StringName] = {}
var pony: Activity
var pony_toy: Node3D
var riding_pony := false
var saddle_phase := 0.0
var sitting := false
var outfit := 0
var trying_outfit := -1
var story: Activity
var page := 0
var page_time := 0.0
var twinkle_time := 0.0
var gesture: Tween
var feedback := ""
var feedback_time := 0.0


func enter() -> void:
	inside = true
	_open(&"house", ENTRY)


func leave() -> void:
	inside = false
	player.set_playroom_prototype(false)
	stop_voice()
	_clear_room()


func update_visit(player_position: Vector3, delta: float) -> void:
	if traveling:
		return
	var move := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var moving := move.length_squared() > 0.06
	var use := Input.is_action_just_pressed("interact")
	var back := Input.is_action_just_pressed("cancel_ride")
	if trying_outfit >= 0:
		_update_outfit(use, back)
		return
	if riding_pony:
		if use or back:
			_dismount()
		else:
			_update_pony(delta)
		return
	if story != null:
		_update_story(delta, _movement_started() or back)
		return
	if sitting:
		if _movement_started() or back or use:
			sitting = false
			player.end_activity()
			changed.emit()
		return
	if working != null or player.performing_activity:
		return
	if back:
		_go_back()
		return

	var was_near := closest
	var had_feedback := feedback_time > 0.0
	feedback_time = maxf(0.0, feedback_time - delta)
	closest = _nearest(player_position)
	if last_contact != null:
		var separation: Vector3 = last_contact.global_position - player_position
		if Vector2(separation.x, separation.z).length() > CONTACT + 0.23:
			last_contact = null
	if was_near != closest or (had_feedback and feedback_time == 0.0):
		changed.emit()
	if closest == null or (closest == last_contact and closest != pops):
		return
	var offset: Vector3 = closest.global_position - player_position
	var automatic := closest != pops and moving and Vector2(offset.x, offset.z).length_squared() < CONTACT * CONTACT
	if use or automatic:
		last_contact = closest
		_activate(closest)


func _movement_started() -> bool:
	return (
		Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")
		or Input.is_action_just_pressed("move_forward") or Input.is_action_just_pressed("move_back")
	)


func can_twirl() -> bool:
	return (
		area in [&"house", &"playroom"]
		and not traveling and not sitting and not riding_pony and working == null
		and not player.performing_activity
	)


func describe(button: String, cancel: String) -> String:
	if traveling:
		return "Climbing the stairs…"
	if trying_outfit >= 0:
		return "%s  ·  %d/%d\nLeft / right to choose. %s to wear it, %s to cancel." % [
			Wardrobe.NAMES[trying_outfit], trying_outfit + 1, Wardrobe.NAMES.size(), button, cancel,
		]
	if riding_pony:
		return "Steer the pony around the living room.\nPress %s or %s to get off." % [button, cancel]
	if story != null:
		var words: String = Dialogue.TEXT[STORY_PAGES[story.activity_id][page]]
		return _wrap_caption(words) + "\n" + str(page + 1) + "/3  ·  Move to stop reading"
	if sitting:
		return "Move or press %s to stand up." % button
	if working != null:
		return working.title + "…"
	if feedback_time > 0.0:
		return feedback
	if closest != null:
		return "%s to %s." % [button, closest.action]
	return ROOM_NAMES[area]


func stop_voice() -> void:
	voice.stop()


func _open(next: StringName, spawn: Vector3) -> void:
	_clear_room()
	area = next
	room = group(self, String(next).capitalize(), Vector3.ZERO)
	build_shell(room, next)
	match area:
		&"house":
			build_living(room)
			_build_pops()
			_build_pony()
			_seat(&"sit_livingsofa", Vector3(-0.90, 0, -2.69), Vector3(-0.90, 0.74, -3.6), PI)
			_portal(&"stairsup", "climb the stairs", STAIRS_UP, &"upstairs")
			_portal(&"exit", "return to the yard", EXIT, &"yard")
		&"upstairs":
			build_landing(room)
			for index in range(ROOM_KEYS.size()):
				var key: StringName = ROOM_KEYS[index]
				_portal(key, "enter " + ROOM_NAMES[key], Vector3(door_x(index), 0, -4.34), key)
			_portal(&"stairsdown", "go downstairs to Pops", STAIRS_DOWN, &"house")
		&"bedroom":
			build_bedroom(room)
			bedroom_activities()
		&"playroom":
			build_playroom(room)
			playroom_activities()
			_seat(&"sit_chair_left", Vector3(-0.46, 0, -0.27), Vector3(-0.46, 0.62, -0.82), PI)
			_seat(&"sit_chair_right", Vector3(0.86, 0, -0.27), Vector3(0.86, 0.62, -0.82), PI)
		&"bonusroom":
			build_bonusroom(room)
			bonus_activities()
		&"parentsroom":
			build_parentsroom(room)
			parents_activities()
	if area in ROOM_KEYS:
		_portal(&"hallway", "return to the upstairs hall", ROOM_EXIT, &"upstairs")
	for station in stations:
		station.area_id = area
		station.changed.connect(_activity_changed)
	player.set_playroom_prototype(area == &"playroom")
	player.move_through_door(to_global(spawn), 0.0)
	_say(INTRO[next])
	changed.emit()


func _clear_room() -> void:
	playroom_surfaces.clear()
	if room != null:
		remove_child(room)
		room.queue_free()
		room = null
	closest = null
	last_contact = null
	working = null
	story = null
	pops = null
	pony = null
	pony_toy = null
	twinkles.clear()
	tree_lit = false
	twinkle_time = 0.0
	stations.clear()
	seats.clear()
	story_results.clear()
	navigation.clear()
	feedback_time = 0.0


func _portal(id: StringName, action: String, contact: Vector3, destination: StringName) -> void:
	var station := _station(id, action, action, "", contact)
	station.sign.hide()
	navigation[id] = destination


func _nearest(where: Vector3) -> Activity:
	var result: Activity
	var nearest := REACH * REACH
	for station in stations:
		var offset := station.global_position - where
		var distance := Vector2(offset.x, offset.z).length_squared()
		if distance < nearest:
			var lift := Vector3.UP * 1.13
			var ray := PhysicsRayQueryParameters3D.create(where + lift, station.global_position + lift, 1)
			if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
				nearest = distance
				result = station
	return result


func _activate(station: Activity) -> void:
	var id := station.activity_id
	feedback_time = 0.0
	if navigation.has(id):
		_travel(navigation[id])
	elif station == pops:
		stop_voice()
		pops_requested.emit()
	elif station == pony:
		_mount()
	elif seats.has(id):
		_sit(station, seats[id])
		_say(1)
		changed.emit()
	elif STORY_PAGES.has(id):
		_begin_story(station)
	elif id == &"dressup":
		trying_outfit = outfit
		player.begin_activity()
		_say(43)
		changed.emit()
	else:
		working = station
		player.begin_activity()
		var to_prop: Vector3 = station.global_position - player.global_position
		if Vector2(to_prop.x, to_prop.z).length() > 0.10:
			player.model.rotation.y = atan2(-to_prop.x, -to_prop.z)
		gesture = player.create_tween().set_trans(Tween.TRANS_SINE)
		gesture.tween_property(player.right_arm, "rotation:x", 1.12, 0.31)
		gesture.parallel().tween_property(player.model, "rotation:x", 0.13, 0.31)
		gesture.tween_property(player.right_arm, "rotation:x", 0.66, 0.34)
		_say(ACTIVITY_VOICE[id][0])
		station.interact()


func _activity_changed(station: Activity, completed: bool) -> void:
	if completed:
		working = null
		if gesture != null:
			gesture.kill()
		player.end_activity()
		_finish(station)
	changed.emit()


func _finish(station: Activity) -> void:
	feedback = station.success
	var voice_ids: Array = ACTIVITY_VOICE[station.activity_id]
	var clip: AudioStream = Dialogue.CLIPS[voice_ids[1]]
	feedback_time = maxf(2.4, clip.get_length())
	_say(voice_ids[1])


func _go_back() -> void:
	if area == &"house":
		_travel(&"yard")
	elif area == &"upstairs":
		_travel(&"house")
	else:
		_travel(&"upstairs")


func _travel(next: StringName) -> void:
	if next == &"yard":
		exit_requested.emit()
	elif area == &"house" or next == &"house":
		var going_up := area == &"house"
		traveling = true
		player.begin_activity()
		var heading: float = 0.0 if going_up else PI
		player.model.rotation.y = heading
		var start: Vector3 = player.global_position
		var gate := STAIRS_UP if going_up else STAIRS_DOWN
		var foot := to_global(gate + Vector3(0, 0, -0.92 if going_up else 0.95))
		var end := foot + (Vector3(0, 1.48, -2.35) if going_up else Vector3(0, -0.85, 2.1))
		_say(48 if going_up else 49)
		changed.emit()
		var climb := create_tween()
		climb.tween_property(player, "global_position", foot, 0.24)
		climb.tween_method(_walk_stairs.bind(foot, end), 0.0, 1.0, 0.98)
		await climb.finished
		player.end_activity()
		traveling = false
		var arrival := Vector3(0, 0.04, 2.56) if going_up else Vector3(-5.58, 0.04, 1.86)
		_open(next, arrival)
	elif next == &"upstairs":
		_open(next, Vector3(door_x(ROOM_KEYS.find(area)), 0.04, -2.85))
	else:
		_open(next, Vector3(3.86, 0.04, 3.50))


func _walk_stairs(progress: float, start: Vector3, end: Vector3) -> void:
	var stride := sin(progress * TAU * 4.0) * (1.0 - progress) * 0.66
	player.global_position = start.lerp(end, progress)
	player.left_leg.rotation.x = stride
	player.right_leg.rotation.x = -stride
	player.left_arm.rotation.x = -stride * 0.62
	player.right_arm.rotation.x = stride * 0.62


func _sit(station: Activity, where: Vector3) -> void:
	sitting = true
	player.begin_activity()
	player.sit_for_activity(station.rotation.y)
	player.model.position = player.to_local(to_global(where)) - Vector3.UP * 0.47


func _begin_story(station: Activity) -> void:
	story = station
	if story_results.has(station.activity_id):
		story_results[station.activity_id].hide()
	player.begin_activity()
	if station.activity_id == &"cozyread":
		_sit(station, Vector3(-4.48, 0.74, -3.52))
		player.model.rotation.y = PI
	page = 0
	_narrate_page()


func _update_story(delta: float, interrupted: bool) -> void:
	if interrupted:
		stop_voice()
		story = null
		sitting = false
		player.end_activity()
		changed.emit()
		return
	page_time -= delta
	if page_time > 0:
		return
	if page == STORY_PAGES[story.activity_id].size() - 1:
		var finished := story
		story = null
		if story_results.has(finished.activity_id):
			story_results[finished.activity_id].show()
		if not sitting:
			player.end_activity()
		_finish(finished)
		changed.emit()
	else:
		page += 1
		_narrate_page()


func _narrate_page() -> void:
	var id: int = STORY_PAGES[story.activity_id][page]
	var clip: AudioStream = Dialogue.CLIPS[id]
	page_time = clip.get_length() + 0.35
	_say(id)
	changed.emit()


func _wrap_caption(words: String) -> String:
	if words.length() <= 52:
		return words
	var cut := words.rfind(" ", 52)
	if cut < 0:
		cut = words.find(" ", 52)
	return words.left(cut) + "\n" + words.substr(cut + 1) if cut > 0 else words


func _update_outfit(use: bool, back: bool) -> void:
	if use or back:
		if use:
			outfit = trying_outfit
			_finish(closest)
		else:
			stop_voice()
			player.wardrobe.wear(outfit)
		trying_outfit = -1
		player.end_activity()
		changed.emit()
		return
	var step := int(Input.is_action_just_pressed("move_right")) - int(Input.is_action_just_pressed("move_left"))
	if step != 0:
		trying_outfit = posmod(trying_outfit + step, Wardrobe.NAMES.size())
		player.wardrobe.wear(trying_outfit)
		changed.emit()


func _say(id: int) -> void:
	announcing.emit()
	voice.stream = Dialogue.CLIPS[id]
	voice.play()


func _process(delta: float) -> void:
	if not playroom_surfaces.is_empty():
		var local_position := room.to_local(player.global_position)
		for surface in playroom_surfaces:
			surface.set_shader_parameter("player_floor", Vector2(local_position.x, local_position.z))
	if not tree_lit:
		return
	twinkle_time += delta
	for index in range(twinkles.size()):
		twinkles[index].visible = sin(twinkle_time * (2.3 + index % 4 * 0.28) + index * 1.15) > -0.41


func _build_pops() -> void:
	pops = _station(&"pops", "Pops", "talk to Pops", "", Vector3(4.50, 0, -1.67))
	pops.conversation_role = &"pops"
	pops.sign.position = Vector3(0, 2.36, -1.05)
	var recliner := group(pops, "BrownRecliner", Vector3(0, 0, -1.18))
	var leather := Color("87543e")
	_fixed_box(recliner, Vector3(0, 0.38, 0), Vector3(1.43, 0.76, 1.30), leather)
	ball(recliner, Vector3(0.0, 1.12, -0.46), Vector3(1.17, 1.56, 0.50), leather).rotation.x = -0.16
	for side: int in [-1, 1]:
		ball(recliner, Vector3(side * 0.59, 0.85, 0.10), Vector3(0.39, 0.32, 1.03), leather.lightened(0.16))
	var skin := Color("dca387")
	var shirt := Color("92a1a7")
	ball(recliner, Vector3(0, 1.18, -0.18), Vector3(0.72, 0.71, 0.49), shirt)
	ball(recliner, Vector3(0, 1.75, -0.24), Vector3(0.49, 0.56, 0.49), skin)
	ball(recliner, Vector3(0, 1.96, -0.30), Vector3(0.50, 0.25, 0.45), Color("cfc3ae"))
	for side: int in [-1, 1]:
		ball(recliner, Vector3(side * 0.102, 1.78, -0.004), Vector3(0.064, 0.056, 0.045), INK)
		box(recliner, Vector3(side * 0.102, 1.82, 0.017), Vector3(0.139, 0.019, 0.021), INK)
		ball(recliner, Vector3(side * 0.36, 0.94, 0.27), Vector3(0.18, 0.18, 0.50), skin)
		ball(recliner, Vector3(side * 0.18, 0.75, 0.43), Vector3(0.27, 0.25, 0.60), Color("73797a"))
		ball(recliner, Vector3(side * 0.18, 0.46, 0.68), Vector3(0.28, 0.61, 0.24), Color("73797a"))
		ball(recliner, Vector3(side * 0.18, 0.15, 0.77), Vector3(0.29, 0.19, 0.43), WALNUT)


func _build_pony() -> void:
	pony = _station(&"ridepony", "Ride-on pony", "ride your pony", "", PONY_PARKING)
	pony.sign.position.y = 1.46
	pony_toy = group(pony, "CreamAndPinkPony", Vector3.ZERO)
	ball(pony_toy, Vector3(0, 0.57, 0.05), Vector3(0.63, 0.59, 1.16), CREAM)
	ball(pony_toy, Vector3(0, 0.91, -0.41), Vector3(0.40, 0.78, 0.44), CREAM).rotation.x = -0.29
	ball(pony_toy, Vector3(0, 1.16, -0.59), Vector3(0.44, 0.37, 0.60), CREAM)
	ball(pony_toy, Vector3(0, 1.07, -0.82), Vector3(0.38, 0.21, 0.27), ROSE)
	ball(pony_toy, Vector3(0, 0.88, 0.12), Vector3(0.54, 0.14, 0.64), ROSE)
	for side: int in [-1, 1]:
		ball(pony_toy, Vector3(side * 0.13, 1.40, -0.46), Vector3(0.13, 0.21, 0.12), CREAM)
		ball(pony_toy, Vector3(side * 0.145, 1.43, -0.515), Vector3(0.058, 0.11, 0.032), ROSE)
		ball(pony_toy, Vector3(side * 0.19, 1.20, -0.62), Vector3(0.067, 0.075, 0.060), INK)
		for z in [-0.35, 0.55]:
			ball(pony_toy, Vector3(side * 0.22, 0.31, z), Vector3(0.23, 0.52, 0.27), CREAM)
			var wheel := cylinder(pony_toy, Vector3(side * 0.27, 0.14, z), Vector3(0.27, 0.11, 0.27), ROSE)
			wheel.rotation.z = PI * 0.5
	for index in range(5):
		ball(pony_toy, Vector3(0, 1.23 - index * 0.099, -0.35 + index * 0.072), Vector3(0.29, 0.19, 0.23), ROSE.lightened(0.15))
	var tail := ball(pony_toy, Vector3(0, 0.49, 0.63), Vector3(0.24, 0.54, 0.25), ROSE)
	tail.rotation.x = -0.45


func _mount() -> void:
	var move: Vector3 = pony.global_position - player.global_position
	move.y = 0.0
	if player.test_move(player.global_transform, move):
		feedback = "Walk up beside the pony to get on."
		feedback_time = 2.0
		changed.emit()
		return
	player.begin_ride()
	player.global_position += move
	player.ride_can_move = true
	player.pose_on_ride(0.38, 0.25)
	riding_pony = true
	pony.sign.hide()
	_say(41)
	changed.emit()


func _update_pony(delta: float) -> void:
	saddle_phase += player.velocity.length() * delta * 11.0
	player.pose_on_ride(0.40 + sin(saddle_phase) * 0.03, delta)
	pony.global_position = player.global_position
	pony_toy.rotation.y = player.model.rotation.y
	pony_toy.rotation.z = sin(saddle_phase) * 0.024


func _dismount() -> void:
	riding_pony = false
	player.end_ride()
	for side in [1, -1]:
		var step: Vector3 = player.model.global_basis.x * side * 0.83
		if not player.test_move(player.global_transform, step):
			player.global_position += step
			break
	pony_toy.rotation.z = 0.0
	pony.sign.show()
	feedback = "You hopped off your pony!"
	feedback_time = 2.8
	_say(42)
	changed.emit()
