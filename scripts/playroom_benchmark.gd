extends CanvasLayer
## F3 records a short frame-time sample from the actual Xbox preview.

const SAMPLE_SECONDS := 12.0

var frame_times := PackedFloat64Array()
var started_at := 0
var previous_tick := 0
var label := Label.new()


func _ready() -> void:
	layer = 10
	add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	label.position.y = 95.0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_constant_override("outline_size", 8)
	set_process(false)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode == KEY_F3 or event.keycode == KEY_F3):
		if not label.text.is_empty():
			label.text = ""
			set_process(false)
		else:
			frame_times.clear()
			started_at = Time.get_ticks_usec()
			previous_tick = started_at
			label.text = "Measuring frame times for 12 seconds"
			set_process(true)
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	var tick := Time.get_ticks_usec()
	frame_times.append((tick - previous_tick) / 1000.0)
	previous_tick = tick
	var elapsed := (tick - started_at) / 1000000.0
	if elapsed < SAMPLE_SECONDS:
		return
	set_process(false)
	var size := get_viewport().get_texture().get_size()
	frame_times.sort()
	var p95 := frame_times[ceili(frame_times.size() * 0.95) - 1]
	label.text = "%d × %d  |  %.1f fps average  |  %.1f ms p95  |  %.1f ms slowest" % [
		int(size.x), int(size.y), frame_times.size() / elapsed, p95, frame_times[-1]
	]
