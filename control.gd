extends Control

@onready var layer1: Sprite2D = $Vignette
@onready var layer2: Sprite2D = $Layer2
@onready var layer3: Sprite2D = $Layer3
@onready var layer4: Sprite2D = $Layer4
@onready var layer5: Sprite2D = $Layer5

var time := 0.0
var layers: Array
var base_positions: Array[Vector2] = []
var mouse_offset := Vector2.ZERO

var hover_speeds: Array[float] = [0.6, 0.8, 1.0, 1.3, 0.9]
var hover_amps: Array[float] = [6.0, 8.0, 10.0, 12.0, 7.0]
var depths: Array[float] = [0.2, 0.4, 0.6, 0.8, 1.0] 

@export var parallax_px := 20.0          
@export var parallax_smooth := 5.0 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	layers = [layer1, layer2, layer3, layer4, layer5]
	for l in layers:
		base_positions.append(l.position)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time += delta
	
	var vp := get_viewport()
	var half := vp.get_visible_rect().size / 2.0
	var target := ((vp.get_mouse_position() - half) / half).clamp(Vector2(-1, 1), Vector2(1, 1))
	
	mouse_offset = mouse_offset.lerp(target, 1.0 - exp(-parallax_smooth * delta))
	
	for i in layers.size():
		var hover: Vector2 = Vector2(
			sin(time * hover_speeds[i]),
			cos(time * hover_speeds[i] * 0.8)
		) * hover_amps[i]
		
		var parallax: Vector2 = -mouse_offset * parallax_px * depths[i]
		
		layers[i].position = base_positions[i] + hover + parallax
