extends RefCounted

const CHECKPOINTS := [4,8,12,16]
const MENU := "res://scenes/ui/menu.tscn"
const WORLD := "res://scenes/levels/orbit.tscn"
static var path := "user://profile.cfg"
static var adventure := false
static var checkpoint := 0
static var seconds := 0.0
static var prefs := {"Timer":true,"Camera shake":true,"Full detail":true,"Sound":true}
static var loaded := false
static var save_failed := false

static func load_profile():
	if loaded:
		return
	loaded = true
	var data := ConfigFile.new()
	if data.load(path)==OK:
		for option in prefs:
			var value = data.get_value("settings",option,true)
			prefs[option] = value if value is bool else true
		var pad = data.get_value("adventure","pad",0)
		var time = data.get_value("adventure","seconds",0.0)
		if pad is int and pad in CHECKPOINTS and time is float and is_finite(time) and time>=0:
			checkpoint = pad
			seconds = time
	apply()

static func apply():
	AudioServer.set_bus_mute(0,not prefs["Sound"])
	preload("res://scripts/camera/follow.gd").shake_enabled = prefs["Camera shake"]
	preload("res://scripts/ui/telemetry.gd").timer_visible = prefs["Timer"]

static func save():
	var data := ConfigFile.new()
	for option in prefs:
		data.set_value("settings",option,prefs[option])
	data.set_value("adventure","pad",checkpoint)
	data.set_value("adventure","seconds",seconds)
	save_failed = data.save(path)!=OK
	if save_failed:
		push_warning("Unable to save profile")

static func toggle(option: String):
	prefs[option] = not prefs[option]
	apply()
	save()

static func reset_run():
	checkpoint = 0
	seconds = 0.0
	save()
