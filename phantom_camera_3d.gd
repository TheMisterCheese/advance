extends PhantomCamera3D

@onready var pcam: PhantomCamera3D = $PhantomCamera3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_set_pcam_rotation(pcam, event)
