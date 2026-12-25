extends Camera3D
## Look around a point: drag with the right or middle button to turn, Shift and drag to move,
## wheel to zoom.

@export var target := Vector3(0, 1, 0)
@export var distance := 6.0
var yaw := 0.35
var pitch := -0.8


func _ready() -> void:
	_place()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE):
		if event.shift_pressed:
			target -= (global_transform.basis.x * event.relative.x - global_transform.basis.y * event.relative.y) * distance * 0.001
		else:
			yaw -= event.relative.x * 0.005
			pitch = clampf(pitch - event.relative.y * 0.005, -1.5, 0.1)
		_place()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			distance = maxf(distance * 0.9, 0.5)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			distance = minf(distance * 1.1, 200.0)
		_place()


func _place() -> void:
	var back := Basis.from_euler(Vector3(pitch, yaw, 0)) * Vector3(0, 0, distance)
	look_at_from_position(target + back, target)
