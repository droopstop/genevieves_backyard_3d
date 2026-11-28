extends "res://scripts/yard_props.gd"

const Activity := preload("res://scripts/yard_activity.gd")
const NARRATION := {
	"water": preload("res://assets/outdoor-narration/water.mp3"),
	"pick": preload("res://assets/outdoor-narration/pick.mp3"),
	"ladybug": preload("res://assets/outdoor-narration/ladybug.mp3"),
	"birdbath": preload("res://assets/outdoor-narration/birdbath.mp3"),
	"dig": preload("res://assets/outdoor-narration/dig.mp3"),
	"weed": preload("res://assets/outdoor-narration/weed.mp3"),
	"bushes": preload("res://assets/outdoor-narration/bushes.mp3"),
	"treehang": preload("res://assets/outdoor-narration/treehang.mp3"),
}
const WOOD := Color("9b664d")
const SOIL := Color("85593f")
const LEAF := Color("468349")
const WATER := Color("63b8cd")
const GOLD := Color("eec461")

@onready var player = $"../Genevieve"

var stations: Array[Activity] = []


func _ready() -> void:
	_food_garden()
	_birdsong_garden()


func _food_garden() -> void:
	var food := group(self, "FoodGarden", Vector3(7.1, 0, -13.7))
	signpost(food, "Food Garden", Vector3(0, 2.3, -0.7))

	var flowers := _activity(food, "water", "Watering the flowers", "water a flower", "The flowers are watered!", 3, Vector3(-2.35, 0, -0.1))
	_bed(flowers, Vector3(2.5, 0.32, 1.25))
	var blooms: Array[Node3D] = []
	for index in range(3):
		var bloom := group(flowers, "Flower%d" % index, Vector3((index - 1) * 0.73, 0.15, 0))
		cylinder(bloom, Vector3(0, 0.24, 0), Vector3(0.09, 0.48, 0.09), LEAF)
		for petal in range(5):
			var angle := petal * TAU / 5.0
			ball(bloom, Vector3(cos(angle) * 0.16, 0.51, sin(angle) * 0.16), Vector3(0.26, 0.13, 0.26), [Color("f184ab"), Color("bf91d4"), Color("f9a558")][index])
		ball(bloom, Vector3(0, 0.55, 0), Vector3(0.18, 0.13, 0.18), GOLD)
		blooms.append(bloom)
	_set_blooms(blooms, 0.76)
	var can := group(flowers, "WateringCan", Vector3(-1.18, 0.32, 0.65))
	cylinder(can, Vector3.ZERO, Vector3(0.42, 0.35, 0.42), WATER)
	cylinder(can, Vector3(0.23, 0.10, 0), Vector3(0.11, 0.40, 0.11), WATER).rotation.z = -0.92
	var can_home := can.position
	flowers.reset_props = _set_blooms.bind(blooms, 0.76)
	flowers.perform_step = func(index: int) -> Tween:
		var bloom := blooms[index]
		var target := bloom.position + Vector3(-0.49, 1.05, 0)
		var droplets := _drops(flowers, bloom.position + Vector3(0, 0.9, 0))
		var motion := flowers.create_tween()
		motion.tween_property(can, "position", target, 0.24)
		motion.tween_property(can, "rotation:z", -0.75, 0.16)
		motion.tween_callback(droplets.show)
		motion.tween_property(droplets, "position:y", 0.38, 0.35)
		motion.parallel().tween_property(bloom, "scale", Vector3.ONE * 1.15, 0.35)
		motion.tween_callback(droplets.queue_free)
		motion.tween_property(can, "rotation:z", 0.0, 0.13)
		motion.tween_property(can, "position", can_home, 0.24)
		return motion

	var vegetables := _activity(food, "pick", "Picking vegetables", "pick a carrot", "You picked the vegetables!", 3, Vector3(0, 0, -1.15))
	_bed(vegetables, Vector3(2.2, 0.29, 1.2))
	var basket := Vector3(1.04, 0.32, 0.45)
	cylinder(vegetables, basket, Vector3(0.55, 0.36, 0.55), Color("b48551"))
	var carrots: Array[Node3D] = []
	var carrot_starts: Array[Vector3] = []
	for index in range(3):
		var carrot := group(vegetables, "Carrot%d" % index, Vector3((index - 1) * 0.53, 0.19, -0.16))
		cylinder(carrot, Vector3.ZERO, Vector3(0.18, 0.37, 0.18), Color("ed812a"), 0.01).rotation.z = PI
		for blade in range(3):
			ball(carrot, Vector3((blade - 1) * 0.08, 0.25, 0), Vector3(0.09, 0.26, 0.08), LEAF).rotation.z = (blade - 1) * -0.38
		carrots.append(carrot)
		carrot_starts.append(carrot.position)
	vegetables.reset_props = func() -> void:
		for index in range(carrots.size()):
			carrots[index].position = carrot_starts[index]
			carrots[index].rotation.z = 0.0
	vegetables.perform_step = func(index: int) -> Tween:
		var carrot := carrots[index]
		var lift := vegetables.create_tween().set_trans(Tween.TRANS_SINE)
		lift.tween_property(carrot, "position:y", 0.95, 0.30)
		lift.tween_property(carrot, "position", basket + Vector3((index - 1) * 0.10, 0.23, 0), 0.48)
		lift.parallel().tween_property(carrot, "rotation:z", (index - 1) * 0.38, 0.48)
		return lift

	var ladybug := _activity(food, "ladybug", "Looking for the ladybug", "look under the leaf", "You found the ladybug!", 1, Vector3(2.8, 0, 1.15))
	var rock := ball(ladybug, Vector3(0, 0.17, 0), Vector3(0.95, 0.34, 0.75), Color("aab293"))
	var leaf := ball(ladybug, Vector3(0.08, 0.41, 0), Vector3(0.73, 0.096, 0.52), LEAF)
	var bug := group(ladybug, "Ladybug", Vector3(0.10, 0.37, 0))
	ball(bug, Vector3.ZERO, Vector3(0.22, 0.14, 0.26), Color("e64e56"))
	ball(bug, Vector3(0, 0, -0.13), Vector3(0.12, 0.09, 0.11), Color("3c2832"))
	for spot in [Vector3(-0.06, 0.064, 0.02), Vector3(0.06, 0.062, -0.025), Vector3(0.025, 0.061, 0.077)]:
		ball(bug, spot, Vector3(0.05, 0.024, 0.05), Color("3c2832"))
	var hidden_position := bug.position
	bug.hide()
	ladybug.reset_props = func() -> void:
		leaf.rotation.z = 0.0
		bug.position = hidden_position
		bug.hide()
	ladybug.perform_step = func(_index: int) -> Tween:
		var reveal := ladybug.create_tween()
		reveal.tween_property(leaf, "rotation:z", -0.92, 0.38)
		reveal.tween_callback(bug.show)
		reveal.tween_property(bug, "position", rock.position + Vector3(0.18, 0.27, 0.18), 0.42)
		return reveal


func _birdsong_garden() -> void:
	var grove := group(self, "BirdsongGarden", Vector3(-9.6, 0, 0.7))
	signpost(grove, "Birdsong Garden", Vector3(0, 2.4, -1.0))
	var bath := _activity(grove, "birdbath", "Filling the bird bath", "fill the bird bath", "The birds have fresh water!", 1, Vector3(-0.45, 0, 0.35))
	var stone := Color("acb2ad")
	cylinder(bath, Vector3(0, 0.39, 0), Vector3(0.27, 0.78, 0.27), stone)
	cylinder(bath, Vector3(0, 0.09, 0), Vector3(0.55, 0.18, 0.55), stone)
	cylinder(bath, Vector3(0, 0.8, 0), Vector3(1.06, 0.17, 1.06), stone)
	var pool := cylinder(bath, Vector3(0, 0.89, 0), Vector3(0.87, 0.02, 0.87), WATER)
	pool.hide()
	bath.reset_props = pool.hide
	bath.perform_step = func(_index: int) -> Tween:
		var drops := _drops(bath, Vector3(0.26, 1.55, 0))
		drops.show()
		pool.scale = Vector3(0.06, 0.02, 0.06)
		pool.show()
		var fill := bath.create_tween()
		fill.tween_property(drops, "position:y", 0.93, 0.65)
		fill.parallel().tween_property(pool, "scale", Vector3(0.87, 0.02, 0.87), 0.65)
		fill.tween_callback(drops.queue_free)
		return fill

	_dig_site(grove)
	_weed_bed(grove)
	_secret_bushes(grove)
	_tree_branch(grove)


func _dig_site(grove: Node3D) -> void:
	var dig := _activity(grove, "dig", "Filling the yellow bucket", "scoop dirt", "The bucket is full and the shovel is put away!", 3, Vector3(0.67, 0, 3.7))
	cylinder(dig, Vector3(-0.38, 0.035, 0), Vector3(1.55, 0.07, 1.2), SOIL)
	cylinder(dig, Vector3(0.65, 0.24, 0), Vector3(0.55, 0.48, 0.55), GOLD, 0.57)
	var fill := cylinder(dig, Vector3(0.65, 0.34, 0), Vector3(0.51, 0.027, 0.51), SOIL)
	fill.hide()
	var shovel := group(dig, "Shovel", Vector3(-0.93, 0.31, 0.12))
	cylinder(shovel, Vector3(0, 0.34, 0), Vector3(0.082, 0.73, 0.082), WOOD)
	box(shovel, Vector3(0, 0.69, 0), Vector3(0.22, 0.08, 0.11), GOLD)
	ball(shovel, Vector3(0, -0.17, 0), Vector3(0.31, 0.37, 0.11), Color("82949a"))
	var shovel_home := shovel.position
	dig.reset_props = fill.hide
	dig.perform_step = func(index: int) -> Tween:
		var earth := ball(dig, Vector3(-0.38, 0.17, 0), Vector3(0.29, 0.16, 0.24), SOIL)
		var scoop := dig.create_tween().set_trans(Tween.TRANS_SINE)
		scoop.tween_property(shovel, "position", Vector3(-0.38, 0.28, 0), 0.26)
		scoop.tween_property(shovel, "position", Vector3(0.65, 0.71, 0), 0.44)
		scoop.parallel().tween_property(earth, "position", Vector3(0.65, 0.62, 0), 0.44)
		scoop.tween_property(earth, "position:y", 0.43, 0.20)
		scoop.tween_callback(func() -> void:
			fill.position.y = 0.30 + index * 0.075
			fill.show()
			earth.queue_free()
		)
		scoop.tween_property(shovel, "position", shovel_home, 0.28)
		return scoop


func _weed_bed(grove: Node3D) -> void:
	var weed := _activity(grove, "weed", "Weeding the garden", "pull a weed", "The garden is free of weeds!", 3, Vector3(1.8, 0, -1.99))
	_bed(weed, Vector3(1.78, 0.21, 0.86))
	var plants: Array[Node3D] = []
	for index in range(3):
		var plant := group(weed, "Weed%d" % index, Vector3((index - 1) * 0.46, 0.17, 0))
		for stalk in range(3):
			ball(plant, Vector3((stalk - 1) * 0.13, 0.22, 0), Vector3(0.15, 0.48, 0.11), LEAF).rotation.z = (1 - stalk) * 0.53
		ball(plant, Vector3(0, -0.035, 0), Vector3(0.18, 0.28, 0.14), WOOD)
		plants.append(plant)
	weed.reset_props = func() -> void:
		for plant in plants:
			plant.position.y = 0.17
			plant.show()
	weed.perform_step = func(index: int) -> Tween:
		var plant := plants[index]
		var lift := weed.create_tween().set_trans(Tween.TRANS_SINE)
		lift.tween_property(plant, "position:y", 0.85, 0.38)
		lift.tween_interval(0.20)
		lift.tween_callback(plant.hide)
		return lift


func _secret_bushes(grove: Node3D) -> void:
	var station := _activity(grove, "bushes", "Looking between the bushes", "explore the secret bushes", "You explored the secret bushes!", 1, Vector3(-0.47, 0, -5.80))
	var left := ball(station, Vector3(-0.47, 0.50, 0), Vector3(1.36, 1.10, 0.92), Color("68945b"))
	var right := ball(station, Vector3(0.47, 0.44, 0), Vector3(1.31, 0.98, 0.99), Color("7da355"))
	var glow := group(station, "HiddenFlowers", Vector3(0, 0.3, -0.22))
	for index in range(5):
		var x := (index - 2) * 0.19
		cylinder(glow, Vector3(x, -0.08, 0), Vector3(0.055, 0.38, 0.055), LEAF)
		ball(glow, Vector3(x, 0.08 + 0.09 * sin(index), 0), Vector3(0.22, 0.13, 0.23), Color("dca2ed"))
	glow.hide()
	station.reset_props = func() -> void:
		left.position.x = -0.47
		right.position.x = 0.47
		glow.hide()
	station.perform_step = func(_index: int) -> Tween:
		var part := station.create_tween().set_trans(Tween.TRANS_SINE)
		part.tween_property(left, "position:x", -0.96, 0.56)
		part.parallel().tween_property(right, "position:x", 0.96, 0.56)
		part.tween_callback(glow.show)
		part.tween_interval(0.40)
		return part


func _tree_branch(grove: Node3D) -> void:
	var station := _activity(grove, "treehang", "Hanging from the big tree", "hang from the branch", "You hung from the big tree!", 1, Vector3(-0.73, 0, -3.70))
	cylinder(station, Vector3(-0.53, 2.27, 0), Vector3(0.23, 1.15, 0.23), WOOD).rotation.z = PI * 0.5
	var perch := Marker3D.new()
	station.add_child(perch)
	perch.position = Vector3(0, 0, 0.07)
	station.perform_step = func(_index: int) -> Tween:
		return player.hang_from_branch(perch.global_position)


func _activity(parent: Node3D, key: String, title: String, action: String, success: String, count: int, at: Vector3) -> Activity:
	var node := Activity.new()
	node.name = key.capitalize()
	node.title = title
	node.action = action
	node.success = success
	node.step_count = count
	node.audio = NARRATION[key]
	parent.add_child(node)
	node.position = at
	node.sign = signpost(node, action.capitalize(), Vector3(0, 1.25, 0))
	stations.append(node)
	return node


func _bed(parent: Node3D, dimensions: Vector3) -> void:
	var center := Vector3(0, dimensions.y * 0.5, 0)
	box(parent, center, dimensions, WOOD)
	solid_box(parent, center, dimensions)
	box(parent, Vector3(0, dimensions.y, 0), Vector3(dimensions.x - 0.12, 0.045, dimensions.z - 0.12), SOIL)


func _set_blooms(blooms: Array[Node3D], size: float) -> void:
	for bloom in blooms:
		bloom.scale = Vector3.ONE * size


func _drops(parent: Node3D, at: Vector3) -> Node3D:
	var drops := group(parent, "WaterDrops", at)
	for index in range(6):
		ball(drops, Vector3((index % 3 - 1) * 0.09, index * 0.055, 0), Vector3(0.055, 0.12, 0.055), WATER)
	drops.hide()
	return drops
