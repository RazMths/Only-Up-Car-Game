extends Node

# Original mechanical sounds. Build once per session, then let the audio
# mixer loop the samples instead of synthesizing buffers on physics ticks.
const RATE := 22050
static var bank := {}
var channels := {}
var car: RigidBody2D
var rpm := 0.0
var audible := DisplayServer.get_name()!="headless" or "--audio-test" in OS.get_cmdline_user_args()

static func make_sample(kind: String) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	var looped := kind!="Impact"
	var count := RATE if looped else RATE/3
	bytes.resize(count*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 138
	var low := 0.0
	var mid := 0.0
	for i in count:
		var t := float(i)/RATE
		var noise := rng.randf_range(-1,1)
		low += (noise-low)*0.048
		mid += (noise-mid)*0.32
		var value := 0.0
		match kind:
			"Motor":
				var phase := TAU*46*t+0.045*sin(TAU*7*t)
				value = 0.34*sin(phase)+0.21*sin(2*phase)+0.12*sin(4*phase)+0.13*mid
			"Jets": value = (0.7*mid+1.1*low+0.08*noise)*(0.91+0.09*cos(TAU*31*t))
			"Wind": value = low*(1.3+0.28*sin(TAU*2*t))
			"Impact":
				value = 0.68*sin(TAU*(105-145*t)*t)*exp(-16*t)+mid*exp(-30*t)
		if kind!="Motor":
			value *= minf(1,minf(i,count-1-i)/48.0)
		bytes.encode_s16(i*2,roundi(clampf(value,-0.98,0.98)*32767))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	if looped:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = count
	return stream

func _ready():
	car = get_parent()
	for channel in ["Motor","Jets","Wind","Impact"]:
		if not bank.has(channel):
			bank[channel] = make_sample(channel)
		if AudioServer.get_bus_index(channel)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,channel)
		var player := AudioStreamPlayer.new()
		player.stream = bank[channel]
		player.bus = channel
		player.volume_db = -72
		add_child(player)
		channels[channel] = player
		if audible and channel!="Impact":
			player.play()

func impact(strength: float):
	channels.Impact.volume_db = lerpf(-18,-4,strength)
	channels.Impact.pitch_scale = lerpf(1.2,0.77,strength)
	if audible:
		channels.Impact.play()

func _process(dt):
	var power: float = car.get_node("Thrusters").power
	var spin: float = absf(car.get_node("Rear").wheel.omega)
	var demand := clampf(spin/52+0.22*absf(car.throttle),0,1)
	rpm = lerpf(rpm,demand,1-exp(-7*dt))
	channels.Motor.pitch_scale = 0.82+1.76*rpm
	channels.Motor.volume_db = -27+12*rpm
	channels.Wind.volume_db = linear_to_db(0.001+0.27*clampf(car.linear_velocity.length()/1200,0,1))
	channels.Jets.volume_db = linear_to_db(0.0001+0.64*power)
	channels.Jets.pitch_scale = 0.79+0.24*power

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree() and audible:
		# Allow the mixer to release its last playback blocks on window close.
		var tree := get_tree()
		tree.auto_accept_quit = false
		tree.paused = true
		for player in channels.values():
			player.stop()
		tree.create_timer(0.25,true,false,true).timeout.connect(tree.quit)

func _exit_tree():
	for player in channels.values():
		player.stop()
		player.stream = null
	channels.clear()
