extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if scale.x > 0:
		scale.x -= 0.01 * delta
	if scale.z > 0:
		scale.z -= 0.01 * delta
