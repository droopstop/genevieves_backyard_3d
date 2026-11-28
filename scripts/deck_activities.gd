extends "res://scripts/yard_props.gd"

const FLOWERS := preload("res://assets/outdoor-narration/deckflowers.mp3")
const TABLE := preload("res://assets/outdoor-narration/settable.mp3")
const CHIMES := preload("res://assets/outdoor-narration/windchimes.mp3")
const CHIME_SOUND := preload("res://assets/deck-wind-chimes.wav")
const PLANK := Color("b28058")
const WARM_PLANK := Color("c59162")
const CREAM := Color("ffebc9")
const TEAL := Color("518d80")
const LEAF := Color("588e4c")


func _ready() -> void:
	for index in range(21):
		var color := WARM_PLANK if index % 3 == 0 else PLANK
		box(self, Vector3(-2.42 + index * 0.242, 0.007, 0), Vector3(0.235, 0.034, 4.30), color)
	for index in range(11):
		box(self, Vector3(-2.40 + index * 0.48, 0.49, -2.10), Vector3(0.085, 0.98, 0.10), CREAM)
	box(self, Vector3(0, 0.98, -2.10), Vector3(5.05, 0.13, 0.16), CREAM)
	solid_box(self, Vector3(0, 0.52, -2.10), Vector3(5.05, 1.06, 0.16))
	signpost(self, "The Deck", Vector3(-0.3, 2.25, -1.65))

	_water_flowers()
	_set_table()
	_ring_chimes()


func contains(position_in_world: Vector3) -> bool:
	var local := to_local(position_in_world)
	return absf(local.x) <= 2.53 and absf(local.z) <= 2.15


func _water_flowers() -> void:
	var station := activity(self, "deckflowers", "Watering the deck flowers", "water a deck flower", "You watered the deck flowers!", FLOWERS, 3, Vector3(-1.85, 0, 0.30))
	var blossoms: Array[Node3D] = []
	for index in range(3):
		var x := -0.62 + index * 0.54
		cylinder(station, Vector3(x, 0.21, 0), Vector3(0.38, 0.42, 0.38), Color("c37b5f"), 0.59)
		cylinder(station, Vector3(x, 0.43, 0), Vector3(0.36, 0.025, 0.36), Color("77573e"))
		var flower := group(station, "Flower%d" % index, Vector3(x, 0.42, 0))
		cylinder(flower, Vector3(0, 0.23, 0), Vector3(0.064, 0.46, 0.064), LEAF)
		ball(flower, Vector3(0.11, 0.18, 0), Vector3(0.26, 0.11, 0.15), LEAF).rotation.z = 0.37
		for petal in range(5):
			var angle := TAU * petal / 5
			ball(flower, Vector3(cos(angle) * 0.13, 0.49, sin(angle) * 0.13), Vector3(0.22, 0.13, 0.20), [Color("ed93ac"), Color("f6cb74"), Color("c9a2dd")][index])
		ball(flower, Vector3(0, 0.53, 0), Vector3(0.16, 0.11, 0.15), CREAM)
		flower.scale = Vector3.ONE * 0.73
		blossoms.append(flower)
	var can := group(station, "WateringCan", Vector3(0.98, 0.18, 0.30))
	cylinder(can, Vector3.ZERO, Vector3(0.38, 0.32, 0.38), TEAL)
	cylinder(can, Vector3(-0.22, 0.08, 0), Vector3(0.10, 0.37, 0.10), TEAL).rotation.z = 0.87
	var home := can.position
	station.reset_props = func() -> void:
		for flower in blossoms:
			flower.scale = Vector3.ONE * 0.73
	station.perform_step = func(index: int) -> Tween:
		var flower := blossoms[index]
		var drops := group(station, "Pour", flower.position + Vector3(0, 1.20, 0))
		for drop in range(5):
			ball(drops, Vector3((drop % 3 - 1) * 0.06, drop * 0.08, 0), Vector3(0.055, 0.10, 0.055), Color("64c4d9"))
		drops.hide()
		var water := station.create_tween().set_trans(Tween.TRANS_SINE)
		water.tween_property(can, "position", flower.position + Vector3(0.43, 0.94, 0), 0.28)
		water.tween_property(can, "rotation:z", 0.68, 0.18)
		water.tween_callback(drops.show)
		water.tween_property(drops, "position:y", flower.position.y + 0.06, 0.43)
		water.parallel().tween_property(flower, "scale", Vector3.ONE * 1.20, 0.43)
		water.tween_callback(drops.queue_free)
		water.tween_property(can, "rotation:z", 0.0, 0.16)
		water.tween_property(can, "position", home, 0.28)
		return water


func _set_table() -> void:
	var station := activity(self, "settable", "Setting the patio table", "set a place", "You set the patio table!", TABLE, 3, Vector3(0.54, 0, 0.46))
	var tabletop := Vector3(2.02, 0.13, 1.18)
	box(station, Vector3(0, 0.88, 0), tabletop, WARM_PLANK)
	solid_box(station, Vector3(0, 0.48, 0), Vector3(tabletop.x, 0.94, tabletop.z))
	for side in [-1, 1]:
		for front in [-1, 1]:
			box(station, Vector3(side * 0.84, 0.43, front * 0.43), Vector3(0.14, 0.86, 0.14), PLANK)
	box(station, Vector3(0, 0.957, 0), Vector3(0.48, 0.026, 1.2), TEAL)
	var places: Array[Node3D] = []
	for index in range(3):
		var place := group(station, "Place%d" % index, Vector3((index - 1) * 0.61, 0.96, 0.05 if index == 1 else 0.25))
		cylinder(place, Vector3.ZERO, Vector3(0.36, 0.026, 0.36), CREAM)
		cylinder(place, Vector3(0.16, 0.055, -0.27), Vector3(0.13, 0.12, 0.13), Color("d18798"), 0.58)
		box(place, Vector3(-0.25, 0.009, 0), Vector3(0.09, 0.02, 0.19), Color("edc583"))
		place.hide()
		places.append(place)
	station.reset_props = func() -> void:
		for place in places:
			place.hide()
	station.perform_step = func(index: int) -> Tween:
		var place := places[index]
		var top := place.position.y
		place.position.y = top + 0.31
		place.show()
		var arrangement := station.create_tween().set_trans(Tween.TRANS_SINE)
		arrangement.tween_property(place, "position:y", top, 0.43)
		return arrangement


func _ring_chimes() -> void:
	var station := activity(self, "windchimes", "Listening to the wind chimes", "ring the wind chimes", "The wind chimes made a pretty song!", CHIMES, 1, Vector3(2.02, 0, -1.00))
	cylinder(station, Vector3(0.43, 1.16, 0), Vector3(0.12, 2.32, 0.12), PLANK)
	box(station, Vector3(0.19, 2.29, 0), Vector3(0.59, 0.10, 0.12), PLANK)
	var hanger := group(station, "ChimeHanger", Vector3(-0.04, 2.23, 0))
	cylinder(hanger, Vector3(0, -0.08, 0), Vector3(0.35, 0.08, 0.35), TEAL)
	for index in range(4):
		var angle := TAU * index / 4
		var height := 0.32 + index * 0.09
		cylinder(hanger, Vector3(cos(angle) * 0.125, -0.16, sin(angle) * 0.125), Vector3(0.016, 0.16, 0.016), CREAM)
		cylinder(hanger, Vector3(cos(angle) * 0.125, -0.24 - height / 2, sin(angle) * 0.125), Vector3(0.057, height, 0.057), Color("ecbb79"))
	var audio := AudioStreamPlayer3D.new()
	audio.stream = CHIME_SOUND
	audio.volume_db = -5.0
	hanger.add_child(audio)
	station.perform_step = func(_index: int) -> Tween:
		audio.play()
		var ring := station.create_tween().set_trans(Tween.TRANS_LINEAR)
		ring.tween_method(_sway_chimes.bind(hanger), 0.0, 1.0, 1.85)
		return ring


func _sway_chimes(progress: float, hanger: Node3D) -> void:
	hanger.rotation.z = sin(progress * TAU * 3.25) * (1.0 - progress) * 0.30
	hanger.rotation.x = sin(progress * TAU * 2.4) * (1.0 - progress) * 0.16
