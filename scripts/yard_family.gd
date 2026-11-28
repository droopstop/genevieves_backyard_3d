extends "res://scripts/yard_props.gd"

const SKIN := Color("dea17d")
const DARK := Color("483330")
const MOMMY_HOME := Vector3(-5.10, 0, -7.19)
const MOMMY_VISIT := Vector3(-3.20, 0, -3.76)
const PAPPY_ENTRY := Vector3(11.85, 0, 5.85)
const PAPPY_VISIT := Vector3(9.40, 0, 6.09)

@onready var player = $"../Genevieve"
var mommy: Activity
var pappy: Activity
var mommy_clock := -8.0
var pappy_clock := -1.5


func _ready() -> void:
	mommy = _person("Mommy", MOMMY_HOME, Color("e98277"), Color("795d82"), Color("754538"), false)
	mommy.hide()
	mommy.available = false
	pappy = _person("Pappy", PAPPY_ENTRY, Color("6a8769"), Color("827561"), Color("a29a8d"), false)
	pappy.hide()
	pappy.available = false
	var gigi := _person("Gigi", Vector3(2.43, 0, -8.48), Color("b688a5"), Color("7d835e"), Color("8d493a"), false)
	gigi.get_node("Character").rotation.y = PI
	var daddy := _person("Daddy", Vector3(2.48, 0, 10.21), Color("5f9ab7"), Color("777375"), Color("453936"), true)
	_chair(daddy)


func _physics_process(delta: float) -> void:
	if player.in_space or player.in_cottage:
		return
	var distance: float = player.global_position.distance_to(PAPPY_VISIT)
	if not pappy.available and (pappy_clock >= 0.0 or distance < 6.0):
		pappy_clock += delta
		_walk(pappy, PAPPY_ENTRY, PAPPY_VISIT, pappy_clock, 2.35)
		if pappy_clock >= 2.35:
			pappy.available = true

	var near_mommy: bool = mommy.available and mommy.global_position.distance_to(player.global_position) < 2.55
	if not near_mommy:
		mommy_clock += delta
	if mommy_clock >= 52.0:
		mommy_clock = -18.0
	if mommy_clock < 3.5:
		_walk(mommy, MOMMY_HOME, MOMMY_VISIT, mommy_clock, 3.5)
		mommy.available = false
	elif mommy_clock <= 45.0:
		mommy.available = true
		mommy.sign.show()
	elif mommy_clock >= 48.5:
		mommy.hide()
		mommy.available = false
	else:
		_walk(mommy, MOMMY_VISIT, MOMMY_HOME, mommy_clock - 45.0, 3.5)
		mommy.available = false


func _walk(person: Activity, start: Vector3, end: Vector3, time: float, duration: float) -> void:
	person.visible = time >= 0.0
	person.position = start.lerp(end, smoothstep(0.0, duration, time))
	person.sign.visible = time >= duration
	var direction := end - start
	var character := person.get_node("Character") as Node3D
	character.rotation.y = atan2(-direction.x, -direction.z)
	var stride := sin(time * 10.0) * 0.39 if time < duration else 0.0
	character.get_node("LeftLeg").rotation.x = stride
	character.get_node("RightLeg").rotation.x = -stride


func _person(display_name: String, at: Vector3, shirt: Color, pants: Color, hair: Color, seated: bool) -> Activity:
	var person := activity(self, display_name.to_lower(), "", "talk to " + display_name, "", null, 1, at)
	person.name = display_name
	person.conversation_role = StringName(display_name.to_lower())
	person.sign.text = display_name
	person.sign.position.y = 2.01 if seated else 2.27
	var character := group(person, "Character", Vector3(0, 0.19 if seated else 0, 0))
	ball(character, Vector3(0, 1.20, 0), Vector3(0.71, 0.69, 0.43), shirt)
	ball(character, Vector3(0, 0.88, 0.025), Vector3(0.53, 0.38, 0.40), pants)
	ball(character, Vector3(0, 1.78, -0.018), Vector3(0.50, 0.52, 0.48), SKIN)
	ball(character, Vector3(0, 1.91, 0.079), Vector3(0.52, 0.39, 0.48), hair)
	if display_name in ["Mommy", "Gigi"]:
		var length := 0.66 if display_name == "Mommy" else 0.43
		ball(character, Vector3(0, 1.68, 0.15), Vector3(0.54, length, 0.41), hair)
	if display_name == "Daddy":
		ball(character, Vector3(0, 1.94, -0.07), Vector3(0.53, 0.22, 0.49), DARK)
		ball(character, Vector3(0, 1.90, -0.265), Vector3(0.42, 0.045, 0.26), DARK)
		box(character, Vector3(0, 1.79, -0.246), Vector3(0.15, 0.028, 0.027), DARK)
	for side in [-1, 1]:
		ball(character, Vector3(side * 0.247, 1.74, -0.035), Vector3(0.091, 0.125, 0.083), SKIN)
		ball(character, Vector3(side * 0.094, 1.797, -0.231), Vector3(0.051, 0.059, 0.043), DARK)
		if display_name == "Daddy":
			box(character, Vector3(side * 0.10, 1.83, -0.251), Vector3(0.12, 0.025, 0.023), DARK)
		ball(character, Vector3(side * 0.34, 1.27, 0), Vector3(0.19, 0.28, 0.22), shirt)
		var arm := ball(character, Vector3(side * 0.38, 1.06, -0.025), Vector3(0.15, 0.37, 0.17), SKIN)
		if seated:
			arm.position.z = -0.15
			arm.rotation.x = 0.87
		var leg := group(character, "LeftLeg" if side == -1 else "RightLeg", Vector3(side * 0.14, 0.83, 0))
		ball(leg, Vector3(0, -0.36, 0.01), Vector3(0.23, 0.67, 0.24), pants)
		ball(leg, Vector3(0, -0.73, -0.065), Vector3(0.24, 0.17, 0.33), DARK)
		if seated:
			leg.rotation.x = 0.94
	ball(character, Vector3(0, 1.744, -0.264), Vector3(0.075, 0.083, 0.064), SKIN)
	ball(character, Vector3(0, 1.685, -0.228), Vector3(0.10, 0.037, 0.036), Color("a15956"))
	return person


func _chair(daddy: Activity) -> void:
	var frame := group(daddy, "CampChair", Vector3(0, 0, 0.26))
	var fabric := Color("648b86")
	box(frame, Vector3(0, 0.59, 0), Vector3(0.93, 0.15, 0.61), fabric)
	box(frame, Vector3(0, 1.04, 0.38), Vector3(0.94, 0.84, 0.14), fabric).rotation.x = -0.12
	for side in [-1, 1]:
		box(frame, Vector3(side * 0.48, 0.85, -0.04), Vector3(0.12, 0.12, 0.67), Color("886c58"))
	solid_box(frame, Vector3(0, 0.33, 0.03), Vector3(0.92, 0.66, 0.58))
