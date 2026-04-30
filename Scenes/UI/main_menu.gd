extends Control

const FOCUS_MODE_SCENE := "res://Scenes/Focus/focus_placeholder.tscn"
const RELAX_MODE_SCENE := "res://Scenes/Relax/relax_mode.tscn"

func _on_focus_pressed() -> void:
	get_tree().change_scene_to_file(FOCUS_MODE_SCENE)

func _on_relax_pressed() -> void:
	get_tree().change_scene_to_file(RELAX_MODE_SCENE)
