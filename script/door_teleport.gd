extends Area2D

@export var is_exit: bool = false
@export_file("*.tscn") var interior_scene: String
@export_file("*.tscn") var transition_scene: String
@export var spawn_marker_name: String = "SpawnPoint"
@export var fallback_spawn_position: Vector2
@export var required_direction: Vector2 = Vector2.UP

var player_ref: CharacterBody2D = null
var is_transitioning: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		player_ref = body


func _on_body_exited(body: Node2D) -> void:
	if body == player_ref:
		player_ref = null


func _physics_process(_delta: float) -> void:
	if is_transitioning or DialogueManager.is_active:
		return

	if not is_instance_valid(player_ref):
		for body in get_overlapping_bodies():
			if body is CharacterBody2D:
				player_ref = body
				break

	if not player_ref:
		return

	if not player_ref.is_moving and is_pressing_required_direction():
		trigger_teleport()


func is_pressing_required_direction() -> bool:
	if required_direction == Vector2.UP:
		return Input.is_action_pressed("ui_up")
	elif required_direction == Vector2.DOWN:
		return Input.is_action_pressed("ui_down")
	elif required_direction == Vector2.LEFT:
		return Input.is_action_pressed("ui_left")
	elif required_direction == Vector2.RIGHT:
		return Input.is_action_pressed("ui_right")
	return false


func trigger_teleport() -> void:
	is_transitioning = true
	var tree: SceneTree = get_tree()
	var player: CharacterBody2D = player_ref
	
	player.can_move = false
	player.input_queue.clear()
	player.is_moving = false

	var transition_instance: Node = null
	if transition_scene != "":
		var packed: PackedScene = load(transition_scene) as PackedScene
		if packed:
			transition_instance = packed.instantiate()
			tree.root.add_child(transition_instance)
			if transition_instance.has_method("fade_out"):
				await transition_instance.fade_out()
			else:
				await tree.create_timer(0.25).timeout

	var world: Node = tree.current_scene
	var target_global_pos: Vector2 = fallback_spawn_position

	if is_exit:
		world.exit_interior(fallback_spawn_position)
		var exit_marker: Node2D = world.find_child(spawn_marker_name, true, false) as Node2D
		if exit_marker:
			target_global_pos = exit_marker.global_position
	else:
		world.enter_interior(interior_scene, fallback_spawn_position)
		var container: Node = world.get_node_or_null("InteriorContainer")
		if container and container.get_child_count() > 0:
			var interior_root: Node = container.get_child(0)
			var enter_marker: Node2D = interior_root.find_child(spawn_marker_name, true, false) as Node2D
			if enter_marker:
				target_global_pos = enter_marker.global_position

	if is_instance_valid(player):
		player.global_position = target_global_pos
		player.target_position = player.position
		player.is_moving = false
		player.input_queue.clear()
		player.facing_direction = -required_direction
		player.update_idle_animation()

	if is_instance_valid(transition_instance):
		if transition_instance.has_method("fade_in"):
			await transition_instance.fade_in()
		transition_instance.queue_free()

	if is_instance_valid(player):
		player.can_move = true

	await tree.create_timer(0.2).timeout
	is_transitioning = false
