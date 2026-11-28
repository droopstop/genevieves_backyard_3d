extends Marker3D
## Tracks an outdoor prop's progress and announces completion.

signal changed(activity: Marker3D, completed: bool)

var activity_id: StringName
var area_id: StringName = &"yard"
var available := true
var conversation_role: StringName = &""
var title: String
var action: String
var success: String
var audio: AudioStream
var step_count := 1
var step := 0
var busy := false
var perform_step: Callable
var reset_props: Callable
var sign: Label3D


func interact() -> void:
	if busy:
		return
	if step == step_count:
		step = 0
		if reset_props.is_valid():
			reset_props.call()

	busy = true
	changed.emit(self, false)
	var animation: Tween = perform_step.call(step)
	await animation.finished
	step += 1
	busy = false
	changed.emit(self, step == step_count)


func prompt(button: String) -> String:
	if busy:
		return title + "…"
	if step == step_count:
		return "Press %s to %s again." % [button, action]
	if step_count > 1:
		return "Press %s to %s  ·  %d/%d" % [button, action, step, step_count]
	return "Press %s to %s." % [button, action]
