extends Control

signal completed
@export_file("*.tscn") var next_scene := "res://scenes/ui/menu.tscn"
var ended := false

func _ready():
	preload("res://scripts/managers/session.gd").load_profile()
	resized.connect(fit)
	fit()
	$Film.finished.connect(finish)
	$Film.play()

func _unhandled_input(event):
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		get_viewport().set_input_as_handled()
		finish()

func finish():
	if ended:
		return
	ended = true
	$Film.stop()
	completed.emit()
	if not next_scene.is_empty() and ResourceLoader.exists(next_scene):
		get_tree().change_scene_to_file.call_deferred(next_scene)
	else:
		hide()

func fit():
	$Film.size = Vector2(16,9)*minf(size.x/16,size.y/9)
	$Film.position = (size-$Film.size)/2
