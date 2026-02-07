extends CharacterBody2D

@onready var animated_sprite = $AnimatedSprite2D

# Sound
@onready var jump_sound = $JumpSound
@onready var run_sound = $RunSound
@onready var land_sound = $LandSound
@onready var start_of_game = position

# background
@onready var bg_music = $"../AudioStreamPlayer"

# Movement
const SPEED = 300.0
const JUMP_VELOCITY = -400.0

# Checkpoint
@onready var spawn_point = position 
var was_in_air = false

func _physics_process(delta: float) -> void:
	# Add gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
		was_in_air = true
	
	# Handle Landing Sound
	if is_on_floor() and was_in_air:
		if land_sound: land_sound.play()
		was_in_air = false

	# Handle jump and Jump Sound
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		if jump_sound: jump_sound.play()

	# Get movement direction
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
		# Handle Running Sound
		if is_on_floor():
			if run_sound and not run_sound.playing:
				run_sound.play()
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if run_sound: run_sound.stop()

	# Apply movement
	move_and_slide()

	# Handle Animations
	if animated_sprite:
		if direction > 0:
			animated_sprite.flip_h = false
		elif direction < 0:
			animated_sprite.flip_h = true

		if is_on_floor():
			if direction == 0:
				animated_sprite.play("IDLE")
			else:
				animated_sprite.play("RUNNING")
		else:
			animated_sprite.play("JUMPING")

#Functions
func _on_death_zone_body_entered(body: Node2D) -> void:
	if body == self:
		_respawn()

func _on_death_zone_2_body_entered(body: Node2D) -> void:
	if body == self:
		_respawn()

# handle death logic
func _respawn():
	position = spawn_point
	velocity = Vector2.ZERO
	if bg_music:
		bg_music.pitch_scale = 1.0
	print("Player died! Respawning at checkpoint.")

func _on_stage_2_trigger_body_entered(body: Node2D) -> void:
	if body == self:
		spawn_point = position 
		print("Stage 2 Checkpoint Saved!")

func _on_stage_3_trigger_body_entered(body: Node2D) -> void:
	if body == self:
		spawn_point = position 
		print("Stage 3 Checkpoint Saved!")

func _on_stage_4_trigger_body_entered(body: Node2D) -> void:
	if body == self:
		spawn_point = position
		print("Stage 4 Checkpoint Saved!")
		
func _on_stage_5_trigger_body_entered(body: Node2D) -> void:
	if body == self:
		spawn_point = position
		print("Stage 5 Checkpoint Saved!")

func _on_finish_line_body_entered(body: Node2D) -> void:
	if body == self:
		# Teleport you to the beginning of the game
		position = start_of_game
		# Resets your checkpoint
		spawn_point = start_of_game 
		velocity = Vector2.ZERO
		print("Finish Line reached! Back to Stage 1.")
