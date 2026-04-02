extends Node
# Procedural sound effects using AudioStreamGenerator

var players := {}

func _ready() -> void:
	_create_player("beep", 0.08)
	_create_player("confirm", 0.12)
	_create_player("hit", 0.15)
	_create_player("heal", 0.2)
	_create_player("type", 0.04)
	_create_player("error", 0.15)
	_create_player("battle_start", 0.3)
	_create_player("victory", 0.4)
	_create_player("defeat", 0.35)

func _create_player(id: String, duration: float) -> void:
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 22050
	stream.buffer_length = max(0.1, duration + 0.05)
	var p = AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = -12.0
	add_child(p)
	players[id] = {"player": p, "duration": duration}

func play(id: String) -> void:
	if not players.has(id):
		return
	var entry = players[id]
	var p: AudioStreamPlayer = entry.player
	p.play()
	var playback = p.get_stream_playback()
	if not playback:
		return
	var rate = 22050.0
	var dur = entry.duration
	var samples = int(rate * dur)

	for i in range(samples):
		var t = float(i) / rate
		var sample = 0.0
		match id:
			"beep":
				sample = sin(t * 880.0 * TAU) * (1.0 - t / dur) * 0.3
			"confirm":
				var freq = 440.0 + (t / dur) * 440.0
				sample = sin(t * freq * TAU) * (1.0 - t / dur) * 0.3
			"hit":
				sample = (randf() * 2.0 - 1.0) * (1.0 - t / dur) * 0.4
				sample += sin(t * 120.0 * TAU) * (1.0 - t / dur) * 0.3
			"heal":
				var freq2 = 330.0 + (t / dur) * 660.0
				sample = sin(t * freq2 * TAU) * 0.15
				sample += sin(t * freq2 * 1.5 * TAU) * 0.1
				sample *= (1.0 - t / dur)
			"type":
				sample = (randf() * 2.0 - 1.0) * (1.0 - t / dur) * 0.15
			"error":
				sample = sin(t * 220.0 * TAU) * 0.25
				if int(t * 20.0) % 2 == 0:
					sample = 0.0
				sample *= (1.0 - t / dur)
			"battle_start":
				var freq3 = 200.0 + sin(t * 8.0) * 100.0
				sample = sin(t * freq3 * TAU) * (1.0 - t / dur) * 0.3
			"victory":
				var notes = [523.0, 659.0, 784.0, 1047.0]
				var note_idx = min(int(t / dur * 4.0), 3)
				sample = sin(t * notes[note_idx] * TAU) * (1.0 - t / dur) * 0.25
			"defeat":
				var freq4 = 400.0 - (t / dur) * 300.0
				sample = sin(t * freq4 * TAU) * (1.0 - t / dur) * 0.3

		playback.push_frame(Vector2(sample, sample))
