extends Node
## Tracks each relative's progress and guides the currently selected mission.

signal changed

const Catalog := preload("res://scripts/yard_mission_catalog.gd")

class MissionProgress:
	var definition: Dictionary
	var step_index := 0

	func is_complete() -> bool:
		return step_index >= definition.steps.size()


var giver: StringName
var mission: Dictionary:
	get:
		return active.definition if active != null else {}
var step_index: int:
	get:
		return active.step_index if active != null else 0
var completed: bool:
	get:
		return active != null and active.is_complete()
var next_mission: Dictionary[StringName, int] = {}
var completed_count := 0
var pending_narration: AudioStream

var active: MissionProgress
var progress_by_giver: Dictionary[StringName, MissionProgress] = {}


func talk(character: StringName) -> void:
	giver = character
	active = progress_by_giver.get(character)
	if active == null or active.is_complete():
		var index: int = next_mission.get(character, 0)
		var pool: Array = Catalog.MISSIONS[character]
		active = MissionProgress.new()
		active.definition = pool[index]
		progress_by_giver[character] = active
		next_mission[character] = (index + 1) % pool.size()
	pending_narration = current_step().audio
	changed.emit()


func record(action: StringName, area: StringName) -> bool:
	var step := current_step()
	if step.is_empty() or step.action != action or step.area != area:
		return false
	active.step_index += 1
	if completed:
		completed_count += 1
		pending_narration = Catalog.COMPLETE[giver]
	else:
		pending_narration = current_step().audio
	changed.emit()
	return true


func current_step() -> Dictionary:
	if active == null or completed:
		return {}
	return mission.steps[step_index]


func space_destination() -> StringName:
	var area: StringName = current_step().get("area", &"")
	if area in [&"mars", &"saturn", &"neptune"]:
		return area
	return &""


func describe(controller: bool) -> String:
	if mission.is_empty():
		return "Family missions\nTalk to Mommy, Daddy, Pappy, Gigi, or Pops."
	if completed:
		return "%s complete!\nReturn to %s or talk to another relative." % [mission.title, String(giver).capitalize()]
	var hint: String = current_step().hint
	hint = hint.replace("{twirl}", "Xbox X" if controller else "T")
	return "%s  ·  %s  ·  %d/%d\n%s" % [String(giver).capitalize(), mission.title, step_index + 1, mission.steps.size(), hint]
