extends Node2D

@export var float_offset := Vector2(10, -30)
@export var bob_amplitude := 2.0
@export var bob_speed := 6.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var target: Node2D = null
var time_passed: float = 0.0


func _ready() -> void:
	z_index = 20
	hide()


func _process(delta: float) -> void:
	if not is_instance_valid(target):
		hide()
		return

	time_passed += delta
	var bob_y := sin(time_passed * bob_speed) * bob_amplitude
	global_position = target.global_position + float_offset + Vector2(0, bob_y)


func show_on(new_target: Node2D) -> void:
	target = new_target
	time_passed = 0.0
	show()
	anim.play("interact")


func clear_target() -> void:
	target = null
	hide()
	anim.stop()
