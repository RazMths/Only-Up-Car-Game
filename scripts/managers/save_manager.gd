extends RefCounted

var config := ConfigFile.new()
var path := "user://records.cfg"
var course: String
var dirty := false

func open(key: String):
	course = key
	if path.is_empty():
		return
	var error := config.load(path)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Could not load course records")
		config.clear()

func read(key: String) -> float:
	var value = config.get_value(course, key, 0.0)
	if typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(value) and value > 0:
		return value
	return 0.0

func record(key: String, value: float):
	config.set_value(course, key, value)
	dirty = true

func flush():
	if dirty and not path.is_empty():
		var error := config.save(path)
		dirty = error != OK
		if dirty and not path.is_empty():
			push_warning("Record save failed: " + error_string(error))
