extends CanvasLayer

const Session = preload("res://scripts/managers/session.gd")
var overlay := ColorRect.new()
var resume: Button

func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	layer = 5
	var pause := Button.new()
	pause.text = " II "
	pause.focus_mode = Control.FOCUS_NONE
	pause.pressed.connect(toggle)
	add_child(pause)
	pause.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause.position = Vector2(get_viewport().get_visible_rect().size.x-68,18)
	pause.size = Vector2(48,42)
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.06,0.05,0.06,0.85)
	overlay.hide()
	var center := CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var list := VBoxContainer.new()
	center.add_child(list)
	list.add_theme_constant_override("separation",12)
	for title in ["Resume","Retry","Main menu"]:
		var button := Button.new()
		button.text = title
		button.custom_minimum_size = Vector2(294,54)
		button.add_theme_font_size_override("font_size",21)
		list.add_child(button)
		match title:
			"Resume":
				resume = button
				button.pressed.connect(toggle)
			"Retry": button.pressed.connect(leave.bind(true))
			"Main menu": button.pressed.connect(leave.bind(false))

func toggle():
	get_tree().paused = not get_tree().paused
	overlay.visible = get_tree().paused
	if overlay.visible:
		resume.grab_focus()
	else:
		get_viewport().gui_release_focus()

func leave(retry: bool):
	get_tree().paused = false
	if retry:
		get_tree().reload_current_scene.call_deferred()
	else:
		get_tree().change_scene_to_file.call_deferred(Session.MENU)
