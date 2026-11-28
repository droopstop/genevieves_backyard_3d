extends SceneTree
## Run with Godot using --headless --path . --script tests/cottage.gd.

const Activity := preload("res://scripts/yard_activity.gd")
const Cottage := preload("res://scripts/cottage.gd")
const Catalog := preload("res://scripts/yard_mission_catalog.gd")
const Wardrobe := preload("res://scripts/genevieve_wardrobe.gd")
const ACTIVITIES := {
	&"bedroom": [&"makebed", &"story", &"dressup"],
	&"playroom": [&"dollhouse", &"playkitchen", &"drawboard"],
	&"bonusroom": [&"cozyread", &"puzzle", &"treelights"],
	&"parentsroom": [&"parentsbed", &"photos", &"vase"],
}
const WALK_ACTIONS := [&"move_right", &"move_left", &"move_back", &"move_forward"]

var yard: Node3D
var cottage: Cottage
var failures := 0


func _initialize() -> void:
	call_deferred("_check")


func _check() -> void:
	if DisplayServer.get_name() == "headless":
		Engine.time_scale = 4.0
	yard = (load("res://scenes/backyard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	cottage = yard.get_node("Cottage")
	var yard_environment: Environment = yard.world_environment.environment
	await _settle()
	yard.player.global_position = yard.cottage_door.global_position + Vector3(0, 0.04, 0.85)
	await _settle()
	_expect(yard.objective.text.contains("inside the cottage"), "The exterior door did not advertise entry.")
	await _press(&"interact")
	if not _expect(cottage.area == &"house" and yard.player.in_cottage, "The front door did not open into the living room."):
		quit(1)
		return
	_expect(yard.player.test_move(yard.player.global_transform, Vector3.DOWN * 0.16), "There is no living room floor.")
	_expect(cottage.room.has_node("Staircase") and cottage.pops.has_node("BrownRecliner"), "The living room is missing Pops or the staircase.")
	await _capture("living")

	await _approach(&"pops")
	_expect(yard.missions.giver == &"pops" and yard.missions.mission.title == "Pops' Happy Visit", "Pops did not give his first original mission.")
	_expect(Catalog.MISSIONS[&"pops"].size() == 6, "The original six Pops missions are incomplete.")
	_expect(yard.missions.record(&"stitch", &"yard"), "Pops' first task was not recognized.")
	await _press(&"twirl")
	await create_timer(1.1).timeout
	_expect(yard.missions.completed and yard.missions.giver == &"pops", "Twirl inside did not complete the original Pops mission.")
	await _approach(&"pops")
	_expect(yard.missions.mission.title == "Pops' Garden Helpers", "Pops did not advance to his next mission.")

	await _approach(&"sit_livingsofa", true)
	_expect(cottage.sitting and yard.player.performing_activity, "Walking to the sofa did not make Genevieve sit.")
	await _press(&"move_back")
	_expect(not cottage.sitting and not yard.player.performing_activity, "Movement did not stand Genevieve up.")

	await _approach(&"ridepony", true)
	_expect(cottage.riding_pony and yard.player.riding, "Walking up to the pony did not mount.")
	var first: Vector3 = yard.player.global_position
	await _press(&"move_right", 0.47)
	_expect(first.distance_to(yard.player.global_position) > 0.4, "The indoor pony could not be steered.")
	await _press(&"cancel_ride")
	_expect(not cottage.riding_pony and not yard.player.riding, "Back could not dismount the pony.")

	await _walk_to(Vector2(-5.67, 1.20), &"house")
	Input.action_press("move_forward")
	await create_timer(0.40).timeout
	Input.action_release("move_forward")
	await create_timer(1.5).timeout
	if not _expect(cottage.area == &"upstairs", "Walking into the staircase did not reach the upstairs landing."):
		quit(1)
		return
	_expect(cottage.navigation.size() == 5, "The landing needs four room doors and the stairwell.")
	await _capture("landing")

	for key: StringName in Cottage.ROOM_KEYS:
		await _visit_and_play(key)
		if cottage.area != &"upstairs":
			quit(1)
			return

	await _approach(&"bedroom")
	_expect(not yard.player.playroom_character.visible, "The playroom prototype stayed active in the bedroom.")
	_expect(cottage.area == &"bedroom", "The bedroom could not be revisited.")
	_expect(not _station(&"makebed").get_node("Bedding").visible, "The bed should reset when Genevieve leaves the room.")
	_expect(yard.player.wardrobe.index == 1, "The chosen outfit was lost across room changes.")
	await _press(&"cancel_ride")
	await _approach(&"stairsdown")
	await create_timer(1.5).timeout
	_expect(cottage.area == &"house", "The downstairs staircase did not return to Pops.")
	_expect(cottage.pony.position.is_equal_approx(Cottage.PONY_PARKING), "The pony did not return to its parking spot.")
	await _approach(&"exit", true)
	_expect(not cottage.inside and not yard.player.in_cottage, "The living room exit did not lead back to the yard.")
	_expect(yard.world_environment.environment == yard_environment, "The outdoor lighting did not return.")
	_expect(yard.player.wardrobe.index == 1, "Going outside lost the chosen outfit.")
	_expect(yard.missions.giver == &"pops" and yard.missions.mission.title == "Pops' Garden Helpers", "Going outside lost Pops' mission.")

	if failures == 0:
		print("PASS: original Roku house layout, 12 upstairs activities, outfit choices, stories, room reset, pony, seating, and Pops' missions.")
	quit(0 if failures == 0 else 1)


func _visit_and_play(key: StringName) -> void:
	await _approach(key, true)
	if not _expect(cottage.area == key, "Could not walk into %s." % key):
		return
	if key == &"playroom":
		await _check_playroom_motion()
	for action: StringName in ACTIVITIES[key]:
		if not _expect(_station(action) != null, "Missing original activity %s." % action):
			return
		await _approach(action, true)
		if action == &"dressup":
			_expect(cottage.trying_outfit == 0 and Wardrobe.NAMES.size() == 11, "The original eleven-outfit chooser did not open.")
			await _press(&"move_right")
			_expect(cottage.trying_outfit == 1 and yard.player.wardrobe.index == 1, "The outfit was not previewed on Genevieve.")
			await _press(&"interact")
			_expect(cottage.outfit == 1, "Confirming did not keep her purple outfit.")
		elif action in [&"story", &"cozyread", &"photos"]:
			_expect(cottage.story != null and cottage.page == 0, "The narration and captions did not begin for %s." % action)
			if action == &"story":
				await _press(&"move_back", 0.37)
				_expect(cottage.story == null, "Walking away did not interrupt the story.")
				await _approach(action, true)
			for _index in range(3):
				cottage.page_time = 0.0
				await _settle()
			_expect(cottage.story == null and cottage.story_results[action].visible, "All three pages did not complete for %s." % action)
			if action == &"cozyread":
				await _press(&"move_back")
		else:
			_expect(cottage.working == _station(action) or _station(action).step == 1, "Walking up did not start %s." % action)
			await create_timer(1.75).timeout
			_expect(_station(action).step == 1, "%s did not finish." % action)
			if action == &"treelights":
				_expect(cottage.tree_lit, "The lights did not stay on after decorating the tree.")
	await _capture(String(key))
	await _approach(&"hallway", true)
	_expect(cottage.area == &"upstairs", "The room door did not return to the upstairs hall.")


func _station(key: StringName) -> Activity:
	for station in cottage.stations:
		if station.activity_id == key:
			return station
	return null


func _check_playroom_motion() -> void:
	var player = yard.player
	var prototype = player.playroom_character
	_expect(prototype != null and prototype.visible, "The playroom character was not activated.")
	if prototype == null:
		return
	var fabric: Color = prototype.skirt_material.get_shader_parameter("fabric_color")
	_expect(fabric == Color(Wardrobe.COLORS[1][0]), "The playroom skirt dropped the selected outfit color.")
	var start: Vector3 = player.global_position
	Input.action_press(&"move_left")
	await create_timer(0.20).timeout
	_expect(player.global_position.distance_to(start) > 0.24, "Genevieve could not walk in the playroom.")
	_expect(absf(prototype.knees[0].rotation.x) + absf(prototype.knees[1].rotation.x) > 0.1, "The walk did not bend a knee.")
	Input.action_release(&"move_left")
	await _settle()
	Input.action_press(&"twirl")
	await create_timer(0.37).timeout
	_expect(yard.twirling and prototype.skirt_material.get_shader_parameter("flare") > 0.35, "The playroom twirl did not flare the skirt.")
	Input.action_release(&"twirl")
	await create_timer(0.70).timeout
	_expect(not yard.twirling and not player.performing_activity, "The playroom twirl did not release movement.")
	_expect(is_zero_approx(prototype.skirt_material.get_shader_parameter("flare")), "The twirl left the skirt flared.")


func _approach(key: StringName, by_walking := false) -> void:
	var station := _station(key)
	if not _expect(station != null, "Missing interior contact %s." % key):
		return
	var target := station.global_position
	var offset := Vector3(-1.04, 0.04, 0) if key == &"hallway" else Vector3(0, 0.04, 1.04)
	if key == &"exit":
		offset.z = -1.04
	yard.player.global_position = target + offset
	yard.player.velocity = Vector3.ZERO
	await _settle()
	if by_walking:
		var direction := &"move_right" if key == &"hallway" else (&"move_back" if key == &"exit" else &"move_forward")
		await _press(direction, 0.33)
	else:
		await _press(&"interact")


func _walk_to(destination: Vector2, area: StringName) -> void:
	for frame in range(220):
		if cottage.area != area:
			break
		var local := cottage.to_local(yard.player.global_position)
		var offset := destination - Vector2(local.x, local.z)
		if offset.length() < 0.23:
			_release_movement()
			await _settle()
			return
		var magnitudes := [offset.x, -offset.x, offset.y, -offset.y]
		for index in range(WALK_ACTIONS.size()):
			if magnitudes[index] > 0.16:
				Input.action_press(WALK_ACTIONS[index])
			else:
				Input.action_release(WALK_ACTIONS[index])
		await physics_frame
	_release_movement()


func _release_movement() -> void:
	for action in WALK_ACTIONS:
		Input.action_release(action)


func _press(action: StringName, duration := 0.10) -> void:
	Input.action_press(action)
	await create_timer(duration).timeout
	Input.action_release(action)
	await _settle()


func _settle() -> void:
	await create_timer(0.13).timeout


func _capture(label: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/backyard-original-house-%s.png" % label)


func _expect(condition: bool, message: String) -> bool:
	if not condition:
		failures += 1
		push_error(message)
	return condition
