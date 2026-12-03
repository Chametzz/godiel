extends Node3D

@export var fighter_p1: Fighter
@export var fighter_p2: Fighter
@export var fall_y: float = -10.0
@export_file("*.tscn") var main_scene: String = "res://scenes/main.tscn"

var _match_ended: bool = false


func _ready() -> void:
	get_tree().paused = false
	for fighter in [fighter_p1, fighter_p2]:
		if fighter != null and not fighter.fell_out.is_connected(_on_fighter_fell_out):
			fighter.fell_out.connect(_on_fighter_fell_out)


func _physics_process(_delta: float) -> void:
	if _match_ended:
		return
	for fighter in [fighter_p1, fighter_p2]:
		if fighter != null and fighter.global_position.y < fall_y:
			fighter.notify_fell_out()


func _on_fighter_fell_out(loser: Fighter) -> void:
	if _match_ended:
		return
	_match_ended = true
	
	await get_tree().create_timer(1.2).timeout
	get_tree().paused = false
	get_tree().change_scene_to_file(main_scene)
