extends Node
class_name FocusDataSource

signal focus_changed(value: float)
signal head_movement_changed(value: float)

@export_range(0.0, 100.0, 1.0) var focus_value: float = 45.0:
	set(value):
		focus_value = clampf(value, 0.0, 100.0)
		focus_changed.emit(focus_value)

@export_range(0.0, 30.0, 0.5) var head_movement: float = 4.0:
	set(value):
		head_movement = clampf(value, 0.0, 30.0)
		head_movement_changed.emit(head_movement)

@export var keyboard_step_per_second: float = 35.0
@export var head_keyboard_step_per_second: float = 12.0

func _ready() -> void:
	focus_changed.emit(focus_value)
	head_movement_changed.emit(head_movement)

func _process(delta: float) -> void:
	var focus_delta := 0.0
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		focus_delta += keyboard_step_per_second * delta
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		focus_delta -= keyboard_step_per_second * delta
	if focus_delta != 0.0:
		focus_value += focus_delta

	var head_delta := 0.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		head_delta += head_keyboard_step_per_second * delta
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		head_delta -= head_keyboard_step_per_second * delta
	if head_delta != 0.0:
		head_movement += head_delta
