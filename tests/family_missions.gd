extends SceneTree
## Run with Godot using --headless --path . --script tests/family_missions.gd.

const Catalog := preload("res://scripts/yard_mission_catalog.gd")

var failures := 0


func _initialize() -> void:
	call_deferred("_check")


func _check() -> void:
	var yard := (load("res://scenes/backyard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	var voice := yard.get_node("MissionNarration") as AudioStreamPlayer
	var relatives: Dictionary[StringName, Marker3D] = {}
	for station in yard.family.stations:
		relatives[station.conversation_role] = station

	yard.family.mommy_clock = 3.4
	yard.family.pappy_clock = 2.4
	await create_timer(0.25).timeout

	for relative: StringName in [&"mommy", &"daddy", &"pappy", &"gigi"]:
		await _talk_to(yard, relatives[relative])
		_expect_mission(yard, voice, relative, 0, 0)

	_expect(yard.missions.record(&"deckflowers", &"deck"), "Gigi's first step failed.")
	await _talk_to(yard, relatives[&"daddy"])
	_expect_mission(yard, voice, &"daddy", 0, 0)
	_expect(not yard.missions.record(&"windchimes", &"deck"), "A paused mission advanced.")
	_expect(yard.missions.record(&"swing", &"playset"), "Daddy's mission failed to complete.")
	_expect(yard.missions.pending_narration == Catalog.COMPLETE[&"daddy"], "Daddy's completion used the wrong voice clip.")

	await _talk_to(yard, relatives[&"gigi"])
	_expect_mission(yard, voice, &"gigi", 0, 1)
	_expect(yard.missions.record(&"windchimes", &"deck"), "Gigi's resumed mission failed to complete.")
	_expect(yard.missions.pending_narration == Catalog.COMPLETE[&"gigi"], "Gigi's completion used the wrong voice clip.")

	await _talk_to(yard, relatives[&"daddy"])
	_expect_mission(yard, voice, &"daddy", 1, 0)
	await _talk_to(yard, relatives[&"mommy"])
	_expect_mission(yard, voice, &"mommy", 0, 0)

	voice.stop()
	yard.queue_free()
	await create_timer(0.25).timeout
	if failures == 0:
		print("PASS: each relative offers and narrates their own mission, with independent progress.")
	quit(0 if failures == 0 else 1)


func _talk_to(yard: Node3D, relative: Marker3D) -> void:
	yard.player.global_position = relative.global_position + Vector3(0, 0.04, -0.95)
	yard.player.velocity = Vector3.ZERO
	await create_timer(0.13).timeout
	_expect(yard.nearby_activity == relative, "Interaction could not select " + relative.name)
	Input.action_press("interact")
	await create_timer(0.09).timeout
	Input.action_release("interact")


func _expect_mission(yard: Node3D, voice: AudioStreamPlayer, relative: StringName, index: int, step: int) -> void:
	var expected: Dictionary = Catalog.MISSIONS[relative][index]
	_expect(yard.missions.giver == relative, "Wrong mission giver after talking to " + relative)
	_expect(yard.missions.mission.title == expected.title, "Wrong mission for " + relative)
	_expect(yard.missions.step_index == step, "Wrong step for " + relative)
	_expect(voice.playing and voice.stream == expected.steps[step].audio, "Wrong narration for " + relative)
	_expect(yard.mission_text.text.begins_with(String(relative).capitalize() + "  ·  "), "HUD did not identify " + relative)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)
