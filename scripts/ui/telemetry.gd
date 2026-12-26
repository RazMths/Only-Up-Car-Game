extends Label

static var timer_visible := true
var progress
var result := ""

func bind(source):
	progress = source
	progress.finished.connect(_finish)

func _finish(_seconds: float, improved: bool):
	result = "SUMMIT   /   NEW BEST" if improved else "SUMMIT"

func _process(_dt):
	if not progress:
		return
	var line := "ALT   %.2f m      BEST   %.2f m" % [progress.height,progress.best]
	if timer_visible or progress.complete:
		line += "      TIME   %.2f s" % progress.elapsed
		if progress.fastest > 0:
			line += "      PB   %.2f s" % progress.fastest
	if progress.complete:
		line += "      " + result + "     R  Retry"
	elif progress.height == 0 and progress.started and is_instance_valid(progress.vehicle) and progress.vehicle.position.y>400:
		line += "      R  Retry"
	text = line
