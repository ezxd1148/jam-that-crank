extends CharacterBody2D

## Speed in pixels per second
@export_range(0, 1000) var speed := 60
@export_range(0, 1000) var run_speed := 70
@export var dodge_speed := 100
@export_range(0, 500) var dodge_duration := 50
@export_range(0, 30) var dodge_cooldown := 5

var invincible := false
var can_dodge := true
var is_dodging := false
var last_direction := Vector2.DOWN

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	if input_dir != Vector2.ZERO:
		last_direction = input_dir
		
	if Input.is_action_just_pressed("dodge") and can_dodge:
		player_dodge(input_dir)
	
	if not is_dodging:
		velocity = input_dir * speed

	move_and_slide()

func player_dodge(current_input: Vector2) -> void:
	can_dodge = false
	is_dodging = true
	invincible = true
	
	var dodge_dir := current_input if current_input != Vector2.ZERO else last_direction
	velocity = dodge_dir * dodge_speed
	
	await get_tree().create_timer(dodge_duration).timeout
	
	is_dodging = false
	invincible = false
	
	await get_tree().create_timer(dodge_cooldown).timeout
	can_dodge = true
		
