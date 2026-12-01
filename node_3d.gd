extends Node3D
@export var target_node: CharacterBody3D
var buttontype = null
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:

	pass



func _on_button_2_pressed() -> void:
	get_tree().quit()
	pass # Replace with function body.


func _on_texture_button_4_pressed() -> void:
	buttontype = "start"
	$ColorRect.show()
	$ColorRect/Fadetimer.start()
	pass # Replace with function body.

func _on_texture_button_3_pressed() -> void:
	buttontype = "start"
	$ColorRect.show()
	$ColorRect/Fadetimer.start()
	pass # Replace with function body.


func _on_texture_button_2_pressed() -> void:
	buttontype = "start"
	$ColorRect.show()
	$ColorRect/Fadetimer.start()
	pass # Replace with function body.


func _on_texture_button_pressed() -> void:
	buttontype = "start"
	$ColorRect.show()
	$ColorRect/Fadetimer.start()
	pass # Replace with function body.


func _on_fadetimer_timeout() -> void:
	if buttontype == "start":
		get_tree().change_scene_to_file("res://main.tscn")
		$ColorRect/AnimationPlayer.play("fadeout")
	
	pass # Replace with function body.
