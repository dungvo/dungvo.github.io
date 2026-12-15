extends AudioStreamPlayer

var bank = {}


func _ready():
	volume_db = -10
	max_polyphony = 3
	for cue in ["bow", "steel", "spell", "hit", "step"]:
		bank[cue] = synthesize(cue)


func sound(cue):
	stream = bank[cue]
	play()


func synthesize(cue):
	var clip = AudioStreamWAV.new()
	clip.mix_rate = 22050
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	var duration = {"hit": .21, "bow": .24, "step": .065, "spell": .5, "steel": .26}[cue]
	var samples = PackedByteArray()
	samples.resize(2 * int(duration * clip.mix_rate))
	var rng = RandomNumberGenerator.new()
	rng.seed = 86
	var noise = 0.0
	for i in range(samples.size() / 2):
		var t = float(i) / clip.mix_rate
		var phase = TAU * t
		var progress = t / duration
		noise = lerpf(noise, rng.randf_range(-1, 1), .35)
		var value = 0.0
		match cue:
			"bow":
				value = .55 * sin(phase * (460 - 175 * progress)) + .45 * noise
			"steel":
				value = noise + .23 * sin(phase * 1670) + .15 * sin(phase * 2110)
			"spell":
				value = .36 * sin(phase * 660) + .34 * sin(phase * 990) + .22 * sin(phase * 1320)
			"hit":
				value = .62 * sin(phase * (153 - 66 * progress)) + noise
			"step":
				value = .25 * sin(phase * 113) + .45 * noise
		var envelope = minf(1, t * 250) * pow(1 - progress, 3)
		samples.encode_s16(i * 2, int(clampf(value, -1, 1) * envelope * 32000))
	clip.data = samples
	return clip
