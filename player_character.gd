extends CharacterBody2D

enum State { MOVE, DODGE } ## Basically just an enumeration for MOVE and DODGE to make it cleaner code

@export_group("Movement")
@export_range(0, 1000, 1, "suffix:px/s") var walk_speed := 60.0
@export_range(0, 1000, 1, "suffix:px/s") var run_speed := 70.0

@export_group("Dodge")
@export_range(0, 1000, 1, "suffix:px/s") var dodge_speed := 200.0
@export_range(0.0, 2.0, 0.01,  "suffix:px/s") var dodge_duration := 0.2
@export_range(0.0, 10.0, 0.05, "suffix:px/s") var dodge_cooldown := 0.5

@onready var sprite_animation: AnimatedSprite2D = $AnimatedSprite2D

var state := State.MOVE
var last_direction := Vector2.DOWN

var _dodge_direction := Vector2.ZERO
var _dodge_time_left := 0.0
var _cooldown_left := 0.0

var invincible: bool:
	get: return state == State.DODGE

func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_dir != Vector2.ZERO:
		last_direction = input_dir
	
	match state:
		State.MOVE:
			_process_move(input_dir)
		State.DODGE:
			_process_dodge(delta)
	
	move_and_slide()
	_update_animation()

func  _process_move(input_dir: Vector2) -> void:
	if Input.is_action_just_pressed("dodge") and _cooldown_left == 0.0:
		_start_dodge(input_dir)
		return

	var speed := run_speed if Input.is_action_pressed("sprint") else walk_speed
	velocity = input_dir * speed

func _start_dodge(input_dir: Vector2) -> void:
	state = State.DODGE
	_dodge_time_left = dodge_duration
	_dodge_direction = (input_dir if input_dir != Vector2.ZERO else last_direction).normalized()

func _process_dodge(delta: float) -> void:
	velocity = _dodge_direction * dodge_speed
	_dodge_time_left -= delta
	if _dodge_time_left <= 0.0:
		state = State.MOVE
		_cooldown_left = dodge_cooldown

func _update_animation() -> void:
	var direction = last_direction
	var state = "idle_"
	##idle
	if velocity != Vector2.ZERO:
		state = "walking_"
		direction = velocity.normalized()
	
	if abs(direction.x) > abs(direction.y):
		sprite_animation.flip_h = direction.x < 0
		sprite_animation.play(state + "right")
	elif direction.y < 0:
		sprite_animation.play(state + "up")
	else:
		sprite_animation.play(state + "down")
	
	##down
	##if Input.is_action_pressed("move_down"):
		#$AnimatedSprite2D.play("idle_down")
	##up
	##if Input.is_action_pressed("move_up"):
		#$AnimatedSprite2D.play("idle_up")
	##right
	##if Input.is_action_pressed("move_right"):
		#$AnimatedSprite2D.play("idle_right")
	##left
	##if Input.is_action_pressed("move_left"):
		#$AnimatedSprite2D.play("idle_right")
	##moving
