extends CanvasLayer

@export var fade_duration: float = 0.25
@onready var color_rect: ColorRect = $ColorRect


func _ready() -> void:
	color_rect.color = Color(0, 0, 0, 0)


func fade_out() -> void:
	var tween := create_tween()
	tween.tween_property(color_rect, "color:a", 1.0, fade_duration).set_trans(Tween.TRANS_SINE)
	await tween.finished


func fade_in() -> void:
	var tween := create_tween()
	tween.tween_property(color_rect, "color:a", 0.0, fade_duration).set_trans(Tween.TRANS_SINE)
	await tween.finished
