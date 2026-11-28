extends Node3D

signal action_completed(action_id: StringName)

const YardActivity := preload("res://scripts/yard_activity.gd")
const Cottage := preload("res://scripts/cottage.gd")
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
@onready var family = $YardFamily
@onready var space_crate = $SpaceCrate
@onready var cottage: Cottage = $Cottage
@onready var cottage_door: Marker3D = $CottageDoor
@onready var world_environment: WorldEnvironment = $WorldEnvironment
@onready var sun: DirectionalLight3D = $Sun
@onready var missions = $YardMissions
@onready var mission_text: Label = $HUD/MissionPanel/Inset/MissionText
@onready var mission_narration: AudioStreamPlayer = $MissionNarration
@onready var mission_marker: Label3D = $MissionMarker
@onready var music: AudioStreamPlayer = $BackyardMusic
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
var near_return_pad := false
var mission_voice_generation := 0
var outdoor_message := ""
var outdoor_message_time := 0.0
var twirling := false
var ride_completed := false
var activity_completed := false
var showing_controller_hints := false
var near_cottage := false
var yard_environment: Environment
var yard_sun_energy: float
var yard_sun_color: Color
var yard_sun_shadows: bool


func _ready() -> void:
	bubble_mesh.radius = 0.5
	bubble_mesh.height = 1.0
	bubble_mesh.radial_segments = 20
	bubble_mesh.rings = 10
	var material := ShaderMaterial.new()
	material.shader = BUBBLE_SHADER
	bubble_mesh.material = material
	hippity_hop.finished.connect(_on_ride_finished)
	for activity: YardActivity in gardens.stations:
		activity.area_id = &"garden" if activity.get_parent().name == &"FoodGarden" else &"grove"
	outdoor_stations.append_array(gardens.stations)
	_register_area(playset.stations, &"playset")
	_register_area(deck.stations, &"deck")
	_register_area(firepit.stations, &"firepit")
	outdoor_stations.append_array(animals.stations)
	outdoor_stations.append_array(family.stations)
	outdoor_stations.append(space_crate.station)
	for outdoor_activity in outdoor_stations:
		outdoor_activity.changed.connect(_on_outdoor_activity_changed)
	space_crate.changed.connect(_refresh_objective)
	space_crate.treasures_found.connect(_on_treasures_found)
	cottage.changed.connect(_refresh_objective)
	cottage.exit_requested.connect(_leave_cottage)
	cottage.pops_requested.connect(_talk_to_pops)
	cottage.announcing.connect(_stop_voice)
	yard_environment = world_environment.environment
	yard_sun_energy = sun.light_energy
	yard_sun_color = sun.light_color
	yard_sun_shadows = sun.shadow_enabled
	missions.changed.connect(_refresh_objective)
	if DisplayServer.get_name() != "headless":
		music.play()
	Input.joy_connection_changed.connect(_update_controller_hints)
	_update_controller_hints(0, false)
	if OS.has_feature("playroom_preview"):
		add_child(preload("res://scripts/playroom_benchmark.gd").new())
		_enter_cottage.call_deferred(&"playroom")


func _register_area(stations: Array[YardActivity], area: StringName) -> void:
	for activity in stations:
		activity.area_id = area
	outdoor_stations.append_array(stations)


func _physics_process(delta: float) -> void:
	_update_mission_marker()
	if cottage.inside:
		_update_cottage(delta)
		return
	if space_crate.on_trip():
		_update_planet(delta)
		return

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
	var door_distance := _ground_distance_squared(player_position, cottage_door.global_position)
	var reach := INTERACTION_DISTANCE * INTERACTION_DISTANCE
	var closest_prop := minf(bubble_distance, minf(hop_distance, door_distance))
	var nearest_activity := _closest_activity(player_position, minf(reach, closest_prop))
	var at_prop := nearest_activity == null and closest_prop <= reach
	var now_near_station := at_prop and closest_prop == bubble_distance
	var now_near_hop := at_prop and not now_near_station and closest_prop == hop_distance
	var now_near_cottage := at_prop and not now_near_station and not now_near_hop
	if now_near_station != near_station or now_near_hop != near_hop or now_near_cottage != near_cottage or nearest_activity != nearby_activity:
		near_station = now_near_station
		near_hop = now_near_hop
		near_cottage = now_near_cottage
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
			_stop_voice()
			hippity_hop.start(player)
			_refresh_objective()
		elif near_cottage:
			_enter_cottage()
		elif nearby_activity != null:
			_interact_nearby()
	_update_activity(delta)


func _interact_nearby() -> void:
	_stop_voice()
	outdoor_message_time = 0.0
	if nearby_activity == space_crate.station:
		interaction_ring.hide()
		space_crate.launch(missions.space_destination())
	elif not nearby_activity.conversation_role.is_empty():
		missions.talk(nearby_activity.conversation_role)
		_play_mission_voice(0.0)
	else:
		working_activity = nearby_activity
		nearby_activity.interact()


func _update_mission_marker() -> void:
	mission_marker.hide()
	if cottage.inside:
		if cottage.pops != null and missions.giver == &"pops" and (missions.completed or missions.current_step().get("area") == &"house"):
			mission_marker.global_position = cottage.pops.sign.global_position + Vector3.UP * 0.32
			mission_marker.show()
		return
	if space_crate.on_trip():
		return

	var current: Dictionary = missions.current_step()
	if current.is_empty() and not missions.completed:
		return
	var target: Node3D
	if missions.completed:
		if missions.giver == &"pops":
			target = $CottageDoor/Sign
		else:
			for relative: YardActivity in family.stations:
				if relative.available and relative.conversation_role == missions.giver:
					target = relative.sign
					break
	elif not missions.space_destination().is_empty():
		target = space_crate.station.sign
	else:
		match current.action:
			&"bubbles":
				target = $BubbleStation/StationLabel
			&"hippityhop":
				if not hippity_hop.is_riding():
					target = $HippityHop/Sign
			&"twirl":
				if current.area == &"deck":
					target = $DeckActivities/Sign
				elif current.area == &"house":
					target = $CottageDoor/Sign
			_:
				var nearest := INF
				for activity in outdoor_stations:
					if activity.available and activity.activity_id == current.action and activity.area_id == current.area:
						var distance: float = player.global_position.distance_squared_to(activity.global_position)
						if distance < nearest:
							target = activity.sign
							nearest = distance
	if target != null:
		mission_marker.global_position = target.global_position + Vector3.UP * 0.32
		mission_marker.show()


func _enter_cottage(initial_room: StringName = &"house") -> void:
	_stop_voice()
	var interior := Environment.new()
	interior.background_mode = Environment.BG_COLOR
	interior.background_color = Color("876f71")
	interior.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	interior.ambient_light_color = Color("fff0da")
	interior.ambient_light_energy = 0.57
	world_environment.environment = interior
	sun.light_energy = 0.30
	sun.light_color = Color("fff0dc")
	sun.shadow_enabled = false
	player.in_cottage = true
	mission_marker.text = "!"
	mission_marker.hide()
	cottage.enter(initial_room)
	if initial_room == &"playroom":
		player.model.rotation.y = PI - 0.32
	_refresh_objective()


func _update_cottage(delta: float) -> void:
	cottage.update_visit(player.global_position, delta)
	if cottage.inside and cottage.can_twirl() and not twirling and Input.is_action_just_pressed("twirl"):
		_twirl()


func _leave_cottage() -> void:
	cottage.leave()
	world_environment.environment = yard_environment
	sun.light_energy = yard_sun_energy
	sun.light_color = yard_sun_color
	sun.shadow_enabled = yard_sun_shadows
	player.in_cottage = false
	player.move_through_door(cottage_door.global_position + Vector3(0, 0.04, 0.83), PI)
	mission_marker.text = "★"
	_refresh_objective()


func _talk_to_pops() -> void:
	_stop_voice()
	missions.talk(&"pops")
	_play_mission_voice(0.0)


func _update_planet(delta: float) -> void:
	var at_pad: bool = space_crate.near_return_pad()
	if Input.is_action_just_pressed("cancel_ride") or (at_pad and Input.is_action_just_pressed("interact")):
		space_crate.return_to_yard()
		return
	if at_pad != near_return_pad:
		near_return_pad = at_pad
		_refresh_objective()
	space_crate.check_treasures(delta)


func _on_treasures_found(action: StringName, area: StringName, voice: AudioStream) -> void:
	_stop_voice()
	outdoor_narration.stream = voice
	outdoor_narration.play()
	_record_action(action, area, voice)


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
		outdoor_message = outdoor_activity.success
		outdoor_message_time = 2.25
		outdoor_narration.stream = outdoor_activity.audio
		outdoor_narration.play()
		_record_action(outdoor_activity.activity_id, outdoor_activity.area_id, outdoor_activity.audio)
	_refresh_objective()


func _ground_distance_squared(from: Vector3, to: Vector3) -> float:
	var difference := from - to
	return Vector2(difference.x, difference.z).length_squared()

func _process(delta: float) -> void:
	var voice_active := narration.playing or hop_narration.playing or outdoor_narration.playing or mission_narration.playing or cottage.voice.playing
	music.volume_db = move_toward(music.volume_db, -31.0 if voice_active else -20.0, delta * 32.0)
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
	_stop_voice()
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
		narration.play()
		_record_action(&"bubbles", &"yard", narration.stream)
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
		hop_narration.play()
		_record_action(&"hippityhop", &"yard", hop_narration.stream)
	_refresh_objective()


func _twirl() -> void:
	twirling = true
	_stop_voice()
	_refresh_objective()
	var spin: Tween = player.twirl()
	await spin.finished
	twirling = false
	if cottage.inside:
		cottage.feedback = "What a lovely twirl!"
		cottage.feedback_time = 2.25
	else:
		outdoor_message = "What a lovely twirl!"
		outdoor_message_time = 2.25
	outdoor_narration.stream = TWIRL_NARRATION
	outdoor_narration.play()
	var area := cottage.area if cottage.inside else (&"deck" if deck.contains(player.global_position) else &"yard")
	_record_action(&"twirl", area, TWIRL_NARRATION)
	_refresh_objective()


func _record_action(action: StringName, area: StringName, voice: AudioStream) -> void:
	action_completed.emit(action)
	if missions.record(action, area):
		_play_mission_voice(voice.get_length() + 0.10 if voice != null else 0.0)


func _stop_voice() -> void:
	narration.stop()
	hop_narration.stop()
	outdoor_narration.stop()
	mission_narration.stop()
	cottage.stop_voice()
	mission_voice_generation += 1


func _play_mission_voice(delay: float) -> void:
	var clip: AudioStream = missions.pending_narration
	if clip == null:
		return
	mission_voice_generation += 1
	var generation := mission_voice_generation
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
	if generation != mission_voice_generation:
		return
	mission_narration.stream = clip
	mission_narration.play()


func _update_controller_hints(_device: int, _connected: bool) -> void:
	showing_controller_hints = not Input.get_connected_joypads().is_empty()
	_refresh_objective()


func _refresh_objective() -> void:
	var interact_hint := "A" if showing_controller_hints else "E"
	mission_text.text = missions.describe(showing_controller_hints)
	if cottage.inside:
		objective.text = "Twirl, Genevieve!" if twirling else cottage.describe(interact_hint, "B" if showing_controller_hints else "Esc")
		controls.text = "Left stick / D-pad  Move       Right stick  Look       A  Interact       B  Back       X  Twirl" if showing_controller_hints else "WASD / arrows  Move       Mouse  Look       E  Interact       Esc  Back       T  Twirl"
		return
	if space_crate.on_trip():
		objective.text = space_crate.describe(interact_hint)
		controls.text = "Left stick  Move       Right stick  Look       B  Return to yard" if showing_controller_hints else "WASD / arrows  Move       Mouse  Look       Esc  Return to yard"
		return

	var mounted: bool = hippity_hop.is_riding()
	if showing_controller_hints:
		controls.text = "Left stick / D-pad  Steer       Right stick  Look" if mounted else "Left stick  Move       Right stick  Look       A  Interact       X  Twirl"
	else:
		controls.text = "WASD / arrows  Steer       Mouse  Look" if mounted else "WASD / arrows  Move       Mouse  Look       E  Interact       T  Twirl       Esc  Free cursor"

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
	elif nearby_activity == space_crate.station:
		var destination: StringName = space_crate.offered_destination(missions.space_destination())
		objective.text = "Press %s to fly to %s." % [interact_hint, String(destination).capitalize()]
	elif near_cottage:
		objective.text = "Press %s to go inside the cottage." % interact_hint
	elif nearby_activity != null:
		objective.text = nearby_activity.prompt(interact_hint)
	elif near_station:
		objective.text = "Press %s to blow bubbles%s." % [interact_hint, " again" if activity_completed else ""]
	elif near_hop:
		objective.text = "Press %s to ride the Hippity Hop%s." % [interact_hint, " again" if ride_completed else ""]
	elif activity_completed and ride_completed:
		objective.text = "Explore the yard or go inside the cottage."
	elif activity_completed:
		objective.text = "Find the Hippity Hop."
	elif ride_completed:
		objective.text = "Find the purple bubble bottle."
	else:
		objective.text = "Explore the yard and try an activity."
