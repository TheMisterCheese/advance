extends CharacterBody3D


var SPEED = 0.0
var MAXSPEED = 32
var JUMP_VELOCITY = 25.5
var turn_speed = 1
var DASHSPEED = 200.0
var dashcool : bool = true
var movetospeed = 32
var can_move: bool = true
var is_homing: bool = false
var bounceheight = 16.0
var is_accelarating = false
var acceleration = 23
var friction = 46
var previous_speed
var max_fov = 85
var base_fov = 95
var horizontal_speed: float
var speed_multiplier = 1.0
var align_speed: float = 12.0

@export var mouse_sensitivity: float = 0.4
@export var gravity: float = 3
@export var min_pitch: float = -89.9
@export var max_pitch: float = 50
@export var basespeedmove: float = 150.0
@export var min_yaw: float = 0
@export var max_yaw: float = 360

@onready var animtree: AnimationTree = $"T-Pose/AnimationTree"
@onready var statemachine: AnimationNodeStateMachinePlayback = animtree.get("parameters/playback")
@onready var camera_noise: PhantomCameraNoiseEmitter3D = $PhantomCameraNoiseEmitter3D
@onready var RunFXtim = $Runfxtim
@onready var Runfx = $Runfx
@onready var jumpsfx = $JumpAU
@onready var detector: Area3D = $Detector
@onready var mesh: Node3D = $"T-Pose/GeneralSkeleton/Cube_002"
@onready var anim: AnimationPlayer = $"T-Pose/AnimationPlayer"
@onready var camera: Marker3D = $Marker3D
@onready var pcam: PhantomCamera3D = $PhantomCamera3D
@onready var tpose: Node3D = $"T-Pose"
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	max_fov = pcam.fov + 15
	base_fov = pcam.fov

	
func _physics_process(delta: float) -> void:
	
	playfootstep()

	

	
	
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * gravity * delta
		

	# Handle jump.
	if Input.is_action_just_pressed("jump"):
		$JumpBufferTimer.start()
		


	if is_on_floor() and !$JumpBufferTimer.is_stopped():
		velocity.y = JUMP_VELOCITY
		jumpsfx.play()
		
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var cam_yaw: float = pcam.get_third_person_rotation().y
	var direction := (Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, cam_yaw)).normalized()

	
	if direction and can_move:
		SPEED = move_toward(SPEED, MAXSPEED, acceleration * delta)
		
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		var target_angle = atan2(direction.x, direction.z)
		mesh.rotation.y = lerp_angle(mesh.rotation.y, target_angle, 6 * delta)

		
		if pcam.fov < max_fov:
			pcam.fov += 0.05
	elif can_move:
		if pcam.fov > base_fov:
			pcam.fov -= 1
		SPEED = move_toward(SPEED, 0, friction * delta)
		velocity.x = move_toward(velocity.x, 0, friction * delta)
		velocity.z = move_toward(velocity.z, 0, friction * delta)
		


	if Input.is_action_just_pressed("dash") and dashcool and can_move:
		dashcool = false
		velocity.x = direction.x * SPEED * DASHSPEED
		velocity.z = direction.z * SPEED * DASHSPEED
		$DashCoolDown.start()
		
		
		
		
	if get_closest_target() != null:
		var main_target = get_closest_target()
		var target_offset: Vector3 = main_target.global_position - global_position
		var distance_to = target_offset.normalized()
	
		if Input.is_action_just_pressed("e") and main_target != null:
			Engine.time_scale = 1.0
			hitstop(0, 0.3)
			is_homing = true
			previous_speed = SPEED
		
			
		if is_homing == true:
			velocity = distance_to * movetospeed
		else:
			pass
		if global_position.distance_to(main_target.global_position) < 1:
			
			if is_homing:
				camera_noise.emit()
				is_homing = false
				velocity.y = bounceheight
				can_move = false
				cam_yaw = pcam.get_third_person_rotation().y
				var launch_dir := -Vector3.FORWARD.rotated(Vector3.UP, cam_yaw)
		
				velocity.x = launch_dir.x * previous_speed * -1
				velocity.z = launch_dir.z * previous_speed * -1
				
				
				$JumpPadTimer.start()

	if is_on_floor():
		print("changing to locomotion")
		statemachine.travel("Locomotion")
		horizontal_speed = Vector2(velocity.x, velocity.z).length()
		animtree.set("parameters/Locomotion/blend_position", horizontal_speed)
	else:
		print("changing to jump locomotion.")
		statemachine.travel("JumpLoco")

		animtree.set("parameters/JumpLoco/blend_position", velocity.y)
	
	
	if is_on_floor() and horizontal_speed > 0.1:
		speed_multiplier = clamp(horizontal_speed / basespeedmove, 0.4, 1.0)
	else:
		speed_multiplier = 3
	
	animtree.advance(delta * speed_multiplier)
	
	
	print(velocity)
	move_and_slide()
	rotateslope(delta)


	
func _on_dash_cool_down_timeout() -> void:
	dashcool = true


func get_closest_target():
	var targets = detector.get_overlapping_areas()
	var closest_target: Area3D = null
	var mindist = 9999999
	var distance = 0
	for target in targets:

		distance = global_position.distance_to(target.global_position)
		
		if distance < mindist:
			mindist = distance
			closest_target = target
			
	return closest_target


func _on_area_3d_area_entered(area: Area3D) -> void:

	if area.is_in_group("Bouncers"):
		is_homing = false
		
		
	
# The function below is made by Phantom Camera team from their default pack! i just adjusted it to my code

func _set_pcam_rotation(pcam: PhantomCamera3D, event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var pcam_rotation_degrees: Vector3
		# Assigns the current 3D rotation of the SpringArm3D node - so it starts off where it is in the editor
		pcam_rotation_degrees = pcam.get_third_person_rotation_degrees()
		# Change the X rotation
		pcam_rotation_degrees.x -= event.relative.y * mouse_sensitivity
		# Clamp the rotation in the X axis so it go over or under the target
		pcam_rotation_degrees.x = clampf(pcam_rotation_degrees.x, min_pitch, max_pitch)
		# Change the Y rotation value
		pcam_rotation_degrees.y -= event.relative.x * mouse_sensitivity
		# Sets the rotation to fully loop around its target, but witout going below or exceeding 0 and 360 degrees respectively
		pcam_rotation_degrees.y = wrapf(pcam_rotation_degrees.y, min_yaw, max_yaw)
		# Change the SpringArm3D node's rotation and rotate around its target
		pcam.set_third_person_rotation_degrees(pcam_rotation_degrees)
		
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_set_pcam_rotation(pcam, event)


func _on_jump_pad_timer_timeout() -> void:
	can_move = true
	pass # Replace with function body.
	
func hitstop(time_scale: float, duration: float) -> void:
	Engine.time_scale = time_scale
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func playfootstep():
	if is_on_floor() and SPEED > 1.0:
		if RunFXtim.is_stopped():
			RunFXtim.start()
	else:
		RunFXtim.stop()



func _on_runfxtim_timeout() -> void:
	Runfx.play()
	pass # Replace with function body.
	
func rotateslope(delta: float) -> void:
	var target_up: Vector3 = get_floor_normal() if is_on_floor() else Vector3.UP
	var target_basis: Basis = Basis()
	target_basis.y = target_up
	target_basis.x = -tpose.global_transform.basis.z.cross(target_up).normalized()
	target_basis.z = target_basis.x.cross(target_up).normalized()
	target_basis = target_basis.orthonormalized()
	
	tpose.global_transform.basis = tpose.global_transform.basis.slerp(target_basis, align_speed * delta)


 
