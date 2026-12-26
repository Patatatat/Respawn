class_name SfxManager
extends Node
## Generates original procedural 16-bit PCM AudioStreamWAV sound effects at runtime.
## Requires zero external audio assets and degrades safely in headless mode.

const SAMPLE_RATE: int = 22050

var muted: bool = false
var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _is_headless: bool = false


func _ready() -> void:
	_is_headless = DisplayServer.get_name() == "headless"
	if _is_headless:
		return

	for i in range(6):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)

	_streams["jump"] = _make_tone(320.0, 540.0, 0.09, 0.22, "triangle")
	_streams["land"] = _make_tone(140.0, 75.0, 0.07, 0.20, "sine")
	_streams["plate_on"] = _make_tone(440.0, 660.0, 0.11, 0.22, "sine")
	_streams["relay_on"] = _make_chord([523.25, 659.25, 783.99], 0.24, 0.18)
	_streams["gate_open"] = _make_tone(240.0, 390.0, 0.14, 0.16, "triangle")
	_streams["death_record"] = _make_tone(420.0, 140.0, 0.22, 0.25, "square")
	_streams["echo_done"] = _make_tone(520.0, 340.0, 0.12, 0.14, "sine")
	_streams["clear_echoes"] = _make_tone(380.0, 180.0, 0.16, 0.18, "triangle")
	_streams["level_complete"] = _make_chord([523.25, 659.25, 783.99, 1046.5], 0.45, 0.20)


func play_sfx(name: String) -> void:
	if muted or _is_headless:
		return
	if not _streams.has(name):
		return
	var stream: AudioStreamWAV = _streams[name] as AudioStreamWAV
	for p in _players:
		if not p.playing:
			p.stream = stream
			p.play()
			return
	if not _players.is_empty():
		_players[0].stream = stream
		_players[0].play()


func set_muted(value: bool) -> void:
	muted = value


func _make_tone(f0: float, f1: float, duration: float, volume: float, wave: String) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * SAMPLE_RATE))
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0

	for i in range(count):
		var t: float = float(i) / float(count)
		var freq: float = lerpf(f0, f1, t)
		var env: float = minf(1.0, t * 20.0) * (1.0 - t)
		var sample: float = 0.0
		match wave:
			"square":
				sample = 1.0 if sin(phase) >= 0.0 else -1.0
			"triangle":
				sample = (2.0 / PI) * asin(sin(phase))
			_:
				sample = sin(phase)
		phase += TAU * freq / float(SAMPLE_RATE)
		var pcm: int = clampi(int(sample * env * volume * 32767.0), -32767, 32767)
		data.encode_s16(i * 2, pcm)

	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _make_chord(freqs: Array, duration: float, volume: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * SAMPLE_RATE))
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	var inv_n: float = 1.0 / float(maxi(1, freqs.size()))

	for i in range(count):
		var t: float = float(i) / float(count)
		var env: float = minf(1.0, t * 18.0) * pow(1.0 - t, 1.3)
		var sum: float = 0.0
		for f in freqs:
			sum += sin(TAU * float(f) * (float(i) / float(SAMPLE_RATE)))
		var pcm: int = clampi(int(sum * inv_n * env * volume * 32767.0), -32767, 32767)
		data.encode_s16(i * 2, pcm)

	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav
