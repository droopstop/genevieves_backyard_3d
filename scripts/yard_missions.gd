extends Node
## One mission at a time. The next required activity stays visible throughout a trip.

signal changed

const Catalog := preload("res://scripts/yard_mission_catalog.gd")

var giver: StringName
var mission: Dictionary = {}
var step_index := 0
var completed := false
var next_mission: Dictionary[StringName, int] = {}
var completed_count := 0
var pending_narration: AudioStream


func talk(character: StringName) -> void:
	if mission.is_empty() or completed:
		var index: int = next_mission.get(character, 0)
		var pool: Array = Catalog.MISSIONS[character]
		mission = pool[index]
		giver = character
		next_mission[character] = (index + 1) % pool.size()
		step_index = 0
		completed = false
	pending_narration = current_step().get("audio")
	changed.emit()


func record(action: StringName, area: StringName) -> bool:
	var step := current_step()
	if step.is_empty() or step.action != action or step.area != area:
		return false
	step_index += 1
	if step_index == mission.steps.size():
		completed = true
		completed_count += 1
		pending_narration = Catalog.COMPLETE[giver]
	else:
		pending_narration = current_step().audio
	changed.emit()
	return true


func current_step() -> Dictionary:
	if mission.is_empty() or completed:
		return {}
	return mission.steps[step_index]


func space_destination() -> StringName:
	var area: StringName = current_step().get("area", &"")
	if area in [&"mars", &"saturn", &"neptune"]:
		return area
	return &""


func describe(controller: bool) -> String:
	if mission.is_empty():
		return "Family missions\nTalk to Mommy, Daddy, Pappy, or Gigi."
	if completed:
		return "%s complete!\nTalk to family for another mission." % mission.title
	var hint: String = current_step().hint
	hint = hint.replace("{twirl}", "Xbox X" if controller else "T")
	return "%s  ·  %d/%d\n%s" % [mission.title, step_index + 1, mission.steps.size(), hint]
