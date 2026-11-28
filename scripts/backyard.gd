extends Node3D

signal action_completed(action_id: StringName)

const YardActivity := preload("res://scripts/yard_activity.gd")
const TWIRL_NARRATION := preload("res://assets/outdoor-narration/twirl.mp3")
const BUBBLE_SHADER := preload("res://assets/bubble.gdshader")
const INTERACTION_DISTANCE := 2.05
const BLOW_DURATION := 1.7
const BUBBLE_INTERVAL := 0.105
const BUBBLE_COUNT := 13


class Bubble:
	var visual: MeshInstance3D
	var velocity: Vector3
	var lifetime: float
	var maximum_size: float
	var age := 0.0


@onready var player = $Genevieve
@onready var station: Marker3D = $BubbleStation
@onready var interaction_ring: MeshInstance3D = $BubbleStation/InteractionRing
@onready var narration: AudioStreamPlayer = $BubbleNarration
@onready var hippity_hop = $HippityHop
@onready var hop_narration: AudioStreamPlayer = $HopNarration
@onready var gardens = $GardenActivities
@onready var playset = $PlaysetActivities
@onready var deck = $DeckActivities
@onready var firepit = $FirepitActivities
@onready var animals = $YardAnimals
@onready var outdoor_narration: AudioStreamPlayer = $OutdoorNarration
@onready var objective: Label = $HUD/ObjectivePanel/Inset/Objective
@onready var controls: Label = $HUD/Controls
@onready var bubble_holder: Node3D = $Bubbles

var bubble_mesh := SphereMesh.new()
var bubbles: Array[Bubble] = []
var blow_time := 0.0
var next_bubble_time := 0.0
var bubbles_left := 0
var near_station := false
var near_hop := false
var outdoor_stations: Array[YardActivity] = []
var nearby_activity: YardActivity
var working_activity: YardActivity
var completed_activities: Dictionary[StringName, bool] = {}
var outdoor_message := ""
var outdoor_message_time := 0.0
var twirling := false
var ride_completed := false
var activity_completed := false
var showing_controller_hints := false


func _ready() -> void:
	bubble_mesh.radius = 0.5
	bubble_mesh.height = 1.0
	bubble_mesh.radial_segments = 20
	bubble_mesh.rings = 10
	var material := ShaderMaterial.new()
	material.shader = BUBBLE_SHADER
	bubble_mesh.material = material
	hippity_hop.finished.connect(_on_ride_finished)
	outdoor_stations.append_array(gardens.stations)
	outdoor_stations.append_array(playset.stations)
	outdoor_stations.append_array(deck.stations)
	outdoor_stations.append_array(firepit.stations)
	outdoor_stations.append_array(animals.stations)
	for outdoor_activity in outdoor_stations:
		outdoor_activity.changed.connect(_on_outdoor_activity_changed)
	Input.joy_connection_changed.connect(_update_controller_hints)
	_update_controller_hints(0, false)


func _physics_process(delta: float) -> void:
	if hippity_hop.is_riding():
		if Input.is_action_just_pressed("cancel_ride"):
			hippity_hop.dismount()
		return

	if outdoor_message_time > 0.0:
		outdoor_message_time = maxf(0.0, outdoor_message_time - delta)
		if outdoor_message_time == 0.0:
			_refresh_objective()

	var player_position: Vector3 = player.global_position
	var bubble_distance := _ground_distance_squared(player_position, station.global_position)
	var hop_distance := _ground_distance_squared(player_position, hippity_hop.global_position)
	var reach := INTERACTION_DISTANCE * INTERACTION_DISTANCE
	var nearest_activity := _closest_activity(player_position, minf(reach, minf(bubble_distance, hop_distance)))
	var now_near_station := nearest_activity == null and bubble_distance <= hop_distance and bubble_distance <= reach
	var now_near_hop := nearest_activity == null and hop_distance < bubble_distance and hop_distance <= reach
	if now_near_station != near_station or now_near_hop != near_hop or nearest_activity != nearby_activity:
		near_station = now_near_station
		near_hop = now_near_hop
		nearby_activity = nearest_activity
		outdoor_message_time = 0.0
		interaction_ring.visible = near_station
		_refresh_objective()

	if working_activity == null and blow_time <= 0.0 and not twirling and Input.is_action_just_pressed("twirl"):
		_twirl()
	elif working_activity == null and blow_time <= 0.0 and not twirling and Input.is_action_just_pressed("interact"):
		if near_station:
			_begin_bubbles()
		elif near_hop:
			narration.stop()
			hop_narration.stop()
			outdoor_narration.stop()
			hippity_hop.start(player)
			_refresh_objective()
		elif nearby_activity != null:
			narration.stop()
			hop_narration.stop()
			outdoor_narration.stop()
			outdoor_message_time = 0.0
			working_activity = nearby_activity
			nearby_activity.interact()
	_update_activity(delta)


func _closest_activity(player_position: Vector3, reach: float) -> YardActivity:
	var nearest: YardActivity
	for outdoor_activity in outdoor_stations:
		if not outdoor_activity.available:
			continue
		var distance := _ground_distance_squared(player_position, outdoor_activity.global_position)
		if distance < reach:
			reach = distance
			nearest = outdoor_activity
	return nearest


func _on_outdoor_activity_changed(outdoor_activity: YardActivity, completed: bool) -> void:
	if not outdoor_activity.busy:
		working_activity = null
	if completed:
		completed_activities[outdoor_activity.name] = true
		action_completed.emit(outdoor_activity.activity_id)
		outdoor_message = outdoor_activity.success
		outdoor_message_time = 2.25
		outdoor_narration.stream = outdoor_activity.audio
		outdoor_narration.play()
	_refresh_objective()


func _ground_distance_squared(from: Vector3, to: Vector3) -> float:
	var difference := from - to
	return Vector2(difference.x, difference.z).length_squared()

func _process(delta: float) -> void:
	for bubble_index in range(bubbles.size() - 1, -1, -1):
		var bubble := bubbles[bubble_index]
		bubble.age += delta
		if bubble.age >= bubble.lifetime:
			bubble.visual.queue_free()
			bubbles.remove_at(bubble_index)
			continue

		var drift := sin(bubble.age * 5.0 + bubble.maximum_size * 12.0) * 0.16
		bubble.visual.position += (bubble.velocity + Vector3(drift, 0, 0)) * delta
		var growth := smoothstep(0.0, 0.36, bubble.age)
		var pop := 1.0 - smoothstep(bubble.lifetime - 0.11, bubble.lifetime, bubble.age)
		var size := maxf(0.01, lerpf(0.055, bubble.maximum_size, growth) * pop)
		bubble.visual.scale = Vector3.ONE * size


func _begin_bubbles() -> void:
	hop_narration.stop()
	outdoor_narration.stop()
	blow_time = BLOW_DURATION
	next_bubble_time = 0.0
	bubbles_left = BUBBLE_COUNT
	player.animate_blowing = true
	_refresh_objective()


func _update_activity(delta: float) -> void:
	if blow_time <= 0.0:
		return

	blow_time = maxf(blow_time - delta, 0.0)
	next_bubble_time -= delta
	while bubbles_left > 0 and next_bubble_time <= 0.0:
		_spawn_bubble()
		bubbles_left -= 1
		next_bubble_time += BUBBLE_INTERVAL

	if blow_time == 0.0:
		player.animate_blowing = false
		activity_completed = true
		action_completed.emit(&"bubbles")
		narration.play()
		_refresh_objective()


func _spawn_bubble() -> void:
	var bubble := Bubble.new()
	bubble.visual = MeshInstance3D.new()
	bubble.visual.mesh = bubble_mesh
	bubble.visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bubble_holder.add_child(bubble.visual)
	bubble.visual.global_position = player.mouth_position()
	bubble.visual.scale = Vector3.ONE * 0.06
	var direction: Vector3 = player.forward_direction().rotated(Vector3.UP, randf_range(-0.57, 0.57))
	bubble.velocity = direction * randf_range(0.42, 1.22) + Vector3.UP * randf_range(0.36, 0.86)
	bubble.maximum_size = randf_range(0.17, 0.47)
	bubble.lifetime = randf_range(2.0, 3.35)
	bubbles.append(bubble)


func _on_ride_finished(completed: bool) -> void:
	if completed:
		ride_completed = true
		action_completed.emit(&"hippityhop")
		hop_narration.play()
	_refresh_objective()


func _twirl() -> void:
	twirling = true
	narration.stop()
	hop_narration.stop()
	outdoor_narration.stop()
	_refresh_objective()
	var spin: Tween = player.twirl()
	await spin.finished
	twirling = false
	action_completed.emit(&"twirl")
	outdoor_message = "What a lovely twirl!"
	outdoor_message_time = 2.25
	outdoor_narration.stream = TWIRL_NARRATION
	outdoor_narration.play()
	_refresh_objective()


func _update_controller_hints(_device: int, _connected: bool) -> void:
	showing_controller_hints = not Input.get_connected_joypads().is_empty()
	_refresh_objective()


func _refresh_objective() -> void:
	var mounted: bool = hippity_hop.is_riding()
	if showing_controller_hints:
		controls.text = "Left stick / D-pad  Steer       Right stick  Look" if mounted else "Left stick  Move       Right stick  Look       A  Interact       X  Twirl"
	else:
		controls.text = "WASD / arrows  Steer       Mouse  Look" if mounted else "WASD / arrows  Move       Mouse  Look       E  Interact       T  Twirl       Esc  Free cursor"

	var interact_hint := "A" if showing_controller_hints else "E"
	if mounted:
		var cancel_hint := "B" if showing_controller_hints else "Esc"
		objective.text = "Ride around the yard.  %s to get off." % cancel_hint
	elif twirling:
		objective.text = "Twirl, Genevieve!"
	elif blow_time > 0.0:
		objective.text = "Watch the bubbles float!"
	elif working_activity != null:
		objective.text = working_activity.prompt(interact_hint)
	elif outdoor_message_time > 0.0:
		objective.text = outdoor_message
	elif nearby_activity != null:
		objective.text = nearby_activity.prompt(interact_hint)
	elif near_station:
		objective.text = "Press %s to blow bubbles%s." % [interact_hint, " again" if activity_completed else ""]
	elif near_hop:
		objective.text = "Press %s to ride the Hippity Hop%s." % [interact_hint, " again" if ride_completed else ""]
	elif activity_completed and ride_completed:
		objective.text = "Explore the gardens, deck, playset, and firepit."
	elif activity_completed:
		objective.text = "Find the Hippity Hop."
	elif ride_completed:
		objective.text = "Find the purple bubble bottle."
	else:
		objective.text = "Explore the yard and try an activity."
