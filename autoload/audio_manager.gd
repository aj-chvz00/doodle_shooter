extends Node
## Audio: buses Music/SFX, pool de reproductores y SFX sintetizados por código
## (AudioStreamWAV), idénticos en Windows, Linux, Android e iOS.
##
## PARA USAR AUDIO REAL: coloca archivos en
##   res://assets/audio/sfx/<id>.ogg   (o .wav/.mp3)  -> sustituyen al sintetizado
##   res://assets/audio/music/<id>.ogg                 -> música (en bucle)
## Ids de SFX usados: shoot, shoot_smg, shoot_heavy, explosion, jump, coin, hit,
## hurt, dash, reload, pickup, powerup, click, flame, throw, death, laser_warn.

const MIX_RATE: int = 22050
const SFX_POOL_SIZE: int = 16
const BUS_MASTER: StringName = &"Master"
const BUS_MUSIC: StringName = &"Music"
const BUS_SFX: StringName = &"SFX"
const SFX_DIR: String = "res://assets/audio/sfx/"
const MUSIC_DIR: String = "res://assets/audio/music/"
const AUDIO_EXTENSIONS: PackedStringArray = ["ogg", "wav", "mp3"]
const NOISE_SEED: int = 1234

var _sfx_cache: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _pool_index: int = 0
var _music_player: AudioStreamPlayer
var _current_music: StringName = &""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_buses()
	for i: int in SFX_POOL_SIZE:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.bus = BUS_SFX
		add_child(player)
		_pool.append(player)
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = BUS_MUSIC
	add_child(_music_player)
	_build_procedural_sfx()
	Events.settings_changed.connect(apply_volumes)
	apply_volumes()


# Crea los buses Music y SFX si no existen (no requiere default_bus_layout.tres)
func _ensure_buses() -> void:
	for bus_name: StringName in [BUS_MUSIC, BUS_SFX]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, BUS_MASTER)


func apply_volumes() -> void:
	_set_bus_linear(BUS_MASTER, float(SaveSystem.get_setting("vol_master", 1.0)))
	_set_bus_linear(BUS_MUSIC, float(SaveSystem.get_setting("vol_music", 0.8)))
	_set_bus_linear(BUS_SFX, float(SaveSystem.get_setting("vol_sfx", 1.0)))


func _set_bus_linear(bus_name: StringName, linear: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	AudioServer.set_bus_mute(idx, linear <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, 0.001)))


# ------------------------------------------------------------------- API
func play_sfx(id: StringName, volume_db: float = 0.0, pitch: float = 1.0, pitch_random: float = 0.0) -> void:
	var stream: AudioStream = _get_sfx(id)
	if stream == null:
		return
	var player: AudioStreamPlayer = _pool[_pool_index]
	_pool_index = (_pool_index + 1) % SFX_POOL_SIZE
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch + randf_range(-pitch_random, pitch_random)
	player.play()


func play_music(id: StringName) -> void:
	if id == _current_music:
		return
	_current_music = id
	var stream: AudioStream = _load_audio(MUSIC_DIR, id)
	if stream == null:
		_music_player.stop()
		return  # Placeholder: aún no hay archivo de música
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	_music_player.stream = stream
	_music_player.play()


func stop_music() -> void:
	_current_music = &""
	_music_player.stop()


# ------------------------------------------------------------ Carga de SFX
func _get_sfx(id: StringName) -> AudioStream:
	if not _sfx_cache.has(id):
		var file_stream: AudioStream = _load_audio(SFX_DIR, id)
		if file_stream != null:
			_sfx_cache[id] = file_stream  # Archivo real tiene prioridad
		else:
			return null
	return _sfx_cache[id] as AudioStream


func _load_audio(dir: String, id: StringName) -> AudioStream:
	for ext: String in AUDIO_EXTENSIONS:
		var path: String = "%s%s.%s" % [dir, id, ext]
		if ResourceLoader.exists(path):
			return load(path) as AudioStream
	return null


# ------------------------------------------------ SFX procedurales (placeholders)
func _build_procedural_sfx() -> void:
	#              id            dur   f0     f1    ruido decay cuadrada vol  suavizado
	_register(&"shoot",       _synth(0.10, 520.0, 120.0, 0.6, 5.0, false, 0.5, 0.35))
	_register(&"shoot_smg",   _synth(0.06, 700.0, 200.0, 0.6, 4.0, false, 0.45, 0.35))
	_register(&"shoot_heavy", _synth(0.18, 300.0, 60.0, 0.7, 5.0, false, 0.6, 0.25))
	_register(&"explosion",   _synth(0.70, 0.0, 0.0, 1.0, 4.0, false, 0.8, 0.08))
	_register(&"jump",        _synth(0.14, 260.0, 620.0, 0.0, 2.0, true, 0.25, 0.35))
	_register(&"coin",        _synth(0.16, 1000.0, 1500.0, 0.0, 3.0, true, 0.25, 0.35))
	_register(&"hit",         _synth(0.08, 200.0, 100.0, 0.8, 5.0, false, 0.5, 0.35))
	_register(&"hurt",        _synth(0.20, 400.0, 120.0, 0.3, 3.0, true, 0.35, 0.35))
	_register(&"dash",        _synth(0.15, 0.0, 0.0, 1.0, 3.0, false, 0.35, 0.15))
	_register(&"reload",      _synth(0.05, 1200.0, 900.0, 0.3, 6.0, true, 0.3, 0.35))
	_register(&"pickup",      _synth(0.25, 500.0, 1000.0, 0.0, 2.0, false, 0.4, 0.35))
	_register(&"powerup",     _synth(0.40, 300.0, 900.0, 0.0, 2.0, true, 0.3, 0.35))
	_register(&"click",       _synth(0.04, 800.0, 700.0, 0.0, 5.0, true, 0.25, 0.35))
	_register(&"flame",       _synth(0.12, 0.0, 0.0, 1.0, 1.5, false, 0.3, 0.2))
	_register(&"throw",       _synth(0.12, 0.0, 0.0, 1.0, 3.0, false, 0.3, 0.12))
	_register(&"death",       _synth(0.50, 400.0, 50.0, 0.3, 3.0, true, 0.4, 0.35))
	_register(&"laser_warn",  _synth(0.30, 1200.0, 1200.0, 0.0, 1.0, false, 0.2, 0.35))


# Guarda el sintetizado solo si no hay archivo real con ese id
func _register(id: StringName, stream: AudioStreamWAV) -> void:
	if _load_audio(SFX_DIR, id) != null:
		return
	_sfx_cache[id] = stream


# Sintetizador mínimo: tono (seno/cuadrada) con barrido de frecuencia + ruido filtrado
func _synth(duration: float, f0: float, f1: float, noise_mix: float, decay: float,
		square: bool, volume: float, smoothing: float) -> AudioStreamWAV:
	var count: int = int(duration * MIX_RATE)
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = NOISE_SEED
	var phase: float = 0.0
	var filtered: float = 0.0
	for i: int in count:
		var t: float = float(i) / float(count)
		var tone: float = 0.0
		if f0 > 0.0:
			phase += lerpf(f0, f1, t) / float(MIX_RATE)
			var wave: float = sin(phase * TAU)
			tone = signf(wave) if square else wave
		filtered = lerpf(filtered, rng.randf_range(-1.0, 1.0), smoothing)
		var sample: float = lerpf(tone, filtered * 2.0, noise_mix) * exp(-decay * t) * volume
		bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = bytes
	return stream
