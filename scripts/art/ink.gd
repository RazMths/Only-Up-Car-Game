extends RefCounted

const BLACK := Color("19181a")
const PAPER := Color("fffdf6")
const RED := Color("cf3425")

# Stable kinks in a second pen stroke keep the drawing still between frames.
static func stroke(canvas: CanvasItem, a: Vector2, b: Vector2, color := BLACK, width := 2.0, wobble := 1.2):
	var points := PackedVector2Array([a])
	var normal := (b-a).normalized().orthogonal()
	var steps := clampi(ceili(a.distance_to(b)/14),3,36)
	for j in range(1,steps):
		var noise := sin(j*48.7+a.x*5.3+a.y)
		points.append(a.lerp(b,float(j)/steps)+normal*noise*wobble)
	points.append(b)
	canvas.draw_polyline(points,color,width,true)

static func hatch(canvas: CanvasItem, p: Vector2, count: int, color := BLACK):
	for i in count:
		var start := p + Vector2(i*5,sin(i*4))
		canvas.draw_line(start,start+Vector2(5, -6-i%4),color,1.2,true)
