extends SceneTree
## Run with Godot using --headless --path . --script tests/cottage.gd.

const Cottage := preload("res://scripts/cottage.gd")
const Activity := preload("res://scripts/yard_activity.gd")
const WALK_ACTIONS := [&"move_right", &"move_left", &"move_back", &"move_forward"]

var failures := 0


func _initialize() -> void:
	call_deferred("_check")


func _check() -> void:
	var yard := (load("res://scenes/backyard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	await create_timer(0.15).timeout
	var cottage := yard.get_node("Cottage") as Cottage
	var yard_environment: Environment = yard.world_environment.environment
	yard.missions.talk(&"daddy")
	_expect(yard.missions.record(&"swing", &"playset"), "Could not seed Daddy's outdoor mission.")
	yard.player.global_position = yard.cottage_door.global_position + Vector3(0, 0.04, 0.86)
	await create_timer(0.12).timeout
	_expect(yard.objective.text.contains("inside the cottage"), "The exterior door did not advertise entry.")
	await _interact()
	_expect(cottage.inside and yard.player.in_cottage, "The exterior door did not enter the cottage.")
	if not cottage.inside:
		quit(1)
		return
	_expect(yard.player.test_move(yard.player.global_transform, Vector3.DOWN * 0.16), "There is no collision floor inside the foyer.")
	_expect(yard.player.spring_arm.spring_length < 3.0, "The orbit camera did not adapt indoors.")
	_expect(yard.mission_text.text.contains("0/4"), "The trail did not initialize at zero.")
	_expect(yard.mission_text.text.contains("[ ]  Living room"), "The checklist did not show an unfinished task marker.")
	_expect(not cottage.trail_award.available, "The gallery was unlocked too early.")
	cottage.update_visit(cottage.to_global(Vector3(-5.05, 0, -0.35)), 0.0)
	_expect(cottage.closest == null, "A partition wall did not block interaction with the bookshelf.")
	cottage.update_visit(yard.player.global_position, 0.0)
	await _capture("foyer")

	# Walk through the real doorways with the same actions as keyboard and controller.
	for visit: Array in [
		[&"books", Vector2(0, 3.65), Vector2(-5.05, 3.65), Vector2(-5.05, 2.25)],
		[&"tea", Vector2(0, 3.65), Vector2(4.52, 3.65), Vector2(4.52, 3.65)],
		[&"toys", Vector2(0, -3.65), Vector2(-4.57, -3.65), Vector2(-4.57, -2.85)],
		[&"picture", Vector2(0, -3.65), Vector2(4.75, -3.65), Vector2(4.75, -4.19)],
	]:
		var key: StringName = visit[0]
		await _walk_to(yard, cottage, visit[1])
		await _walk_to(yard, cottage, visit[2])
		await _walk_to(yard, cottage, visit[3])
		var station: Activity = cottage.closest
		_expect(station != null and station.activity_id == key, "Could not reach and select %s." % key)
		if station == null or station.activity_id != key:
			quit(1)
			return
		_expect(station.step == 0, "%s began with completed steps." % key)
		for step in range(station.step_count):
			await _interact()
			var elapsed := 0.0
			while station.busy and elapsed < 1.5:
				await create_timer(0.10).timeout
				elapsed += 0.10
			_expect(station.step == step + 1, "%s did not advance one step." % key)
		_expect(cottage.finished.has(key), "%s did not award its ribbon." % key)
		await _capture(String(key))
		await _walk_to(yard, cottage, visit[2])
		await _walk_to(yard, cottage, visit[1])

	_expect(cottage.finished.size() == 4 and cottage.trail_award.available, "Four activities did not unlock the gallery.")
	_expect(yard.mission_text.text.contains("[x]  Living room"), "The checklist did not show a finished task marker.")
	_expect(yard.mission_marker.visible, "The gallery did not get a navigation marker.")
	await _walk_to(yard, cottage, Vector2(0, -5.37))
	await _interact()
	await create_timer(0.80).timeout
	var picture := cottage.trail_award.get_node("FinishedPicture") as Node3D
	_expect(picture.visible and yard.mission_text.text.contains("Your picture is on the wall"), "Hanging the picture did not finish the trail.")
	await _capture("gallery")
	await _walk_to(yard, cottage, Vector2(0, 6.06))
	await _interact()
	_expect(not cottage.inside and not yard.player.in_cottage, "The interior door did not return to the yard.")
	_expect(yard.world_environment.environment == yard_environment, "Leaving the cottage did not restore outdoor lighting.")
	_expect(yard.player.spring_arm.spring_length > 4.0, "The outdoor orbit camera was not restored.")
	_expect(yard.missions.giver == &"daddy" and yard.missions.completed, "The outdoor mission changed during the visit.")
	_expect(yard.mission_text.text == yard.missions.describe(false), "Leaving the cottage did not restore the family mission HUD.")

	await _interact()
	_expect(cottage.inside and cottage.finished.size() == 4 and picture.is_visible_in_tree(), "The trail and gallery did not survive a return visit.")
	await _walk_to(yard, cottage, Vector2(0, 3.65))
	await _walk_to(yard, cottage, Vector2(-5.05, 3.65))
	await _walk_to(yard, cottage, Vector2(-5.05, 2.25))
	await _interact()
	await create_timer(0.75).timeout
	_expect(cottage.closest != null and cottage.closest.step == 1 and cottage.finished.size() == 4, "Replay changed the earned ribbon or failed to reset the books.")

	if failures == 0:
		print("PASS: walkable cottage, all four activities, gallery, exit, retained progress, and replay.")
	quit(0 if failures == 0 else 1)


func _walk_to(yard: Node3D, cottage: Cottage, destination: Vector2) -> void:
	for frame in range(350):
		var here := cottage.to_local(yard.player.global_position)
		var offset := destination - Vector2(here.x, here.z)
		if offset.length() < 0.25:
			_release_movement()
			await create_timer(0.25).timeout
			return
		var controls := [offset.x, -offset.x, offset.y, -offset.y]
		for index in range(WALK_ACTIONS.size()):
			if controls[index] > 0.16:
				Input.action_press(WALK_ACTIONS[index])
			else:
				Input.action_release(WALK_ACTIONS[index])
		await physics_frame
	_release_movement()
	var stopped := cottage.to_local(yard.player.global_position)
	_expect(false, "Walking to %s got stuck at %s." % [destination, stopped])


func _release_movement() -> void:
	for action in WALK_ACTIONS:
		Input.action_release(action)


func _interact() -> void:
	Input.action_press("interact")
	await create_timer(0.10).timeout
	Input.action_release("interact")
	await create_timer(0.08).timeout


func _capture(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/backyard-cottage-%s.png" % label)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)
