extends Button

@export_file("*.tscn") var target_scene: String


func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	if not target_scene.is_empty():
		get_tree().paused = false
		get_tree().change_scene_to_file(target_scene)
