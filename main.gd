extends Node3D

@onready var fadeanim: AnimationPlayer = $ColorRect/AnimationPlayer
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	fadeanim.play("Fadein")
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
