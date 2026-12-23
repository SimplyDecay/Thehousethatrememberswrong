extends RefCounted
# All sounds are generated in code, so no audio files are needed.

const RATE := 22050

static func make(kind: String) -> AudioStreamWAV:
	var seconds: float = {"drone": 8.0, "heart": 1.0, "step": 0.18, "tick": 1.0, "knock": 1.4, "sting": 2.0, "rain": 4.0, "music": 9.6, "static": 3.0, "scratch": 1.6, "siren": 4.0, "thud": 0.8}[kind]
	var data := PackedByteArray()
	data.resize(int(seconds * RATE) * 2)
	var low := 0.0
	for i in data.size() / 2:
		var t := float(i) / RATE
		var noise := randf_range(-1.0, 1.0)
		var v := 0.0
		match kind:
			"drone":
				low = lerpf(low, noise, 0.02)
				v = (sin(TAU * 48.0 * t) + sin(TAU * 51.0 * t)) * 0.2 + low * 0.5
			"rain":
				low = lerpf(low, noise, 0.35)
				v = low * 0.5 + (noise * 0.6 if randf() < 0.002 else 0.0)
			"music":
				var notes := [659.0, 587.0, 523.0, 587.0, 659.0, 659.0, 622.0, 523.0, 440.0, 466.0, 392.0, 349.0]
				var at := fmod(t, 0.8)
				var f: float = notes[int(t / 0.8)]
				v = (sin(TAU * f * at) + sin(TAU * f * 3.01 * at) * 0.2) * exp(-at * 4.0) * 0.5
			"static":
				v = noise * (0.25 + 0.2 * sin(t * 9.0) * sin(t * 2.3))
			"scratch":
				low = lerpf(low, noise, 0.6)
				v = (noise - low) * maxf(0.0, sin(TAU * 3.0 * t)) * 0.7
			"siren":
				v = sin(TAU * 700.0 * t - 120.0 * cos(TAU * 0.5 * t)) * 0.25
			"thud":
				v = (sin(TAU * 45.0 * t) + noise * 0.4) * exp(-t * 9.0)
			"heart":
				for beat in [0.0, 0.28]:
					if t >= beat:
						v += sin(TAU * 55.0 * (t - beat)) * exp(-(t - beat) * 22.0)
			"step":
				low = lerpf(low, noise, 0.12)
				v = low * exp(-t * 28.0) * 1.6
			"tick":
				v = noise * exp(-t * 300.0) * 0.6
			"knock":
				for hit in [0.0, 0.4, 0.8]:
					if t >= hit:
						v += (sin(TAU * 110.0 * (t - hit)) + noise * 0.3) * exp(-(t - hit) * 20.0)
			"sting":
				v = (sin(TAU * 233.0 * t) + sin(TAU * 247.0 * t) + sin(TAU * 466.0 * t) + noise * 0.4) * 0.25 * exp(-t * 1.8)
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 30000))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	if kind in ["drone", "heart", "tick", "rain", "static", "siren"]:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = data.size() / 2
	return wav
