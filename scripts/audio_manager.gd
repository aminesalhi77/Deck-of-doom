extends Node
## Original game music and sound effects, with preferences isolated from saves.

const MUSIC_TRACKS := {
	"world": preload("res://assets/audio/music/wilds_ambient.wav"),
	"battle": preload("res://assets/audio/music/battle_pulse.wav"),
}
const SFX_STREAMS := {
	"ui_click": preload("res://assets/audio/sfx/ui_click.wav"),
	"card_select": preload("res://assets/audio/sfx/card_select.wav"),
	"card_deselect": preload("res://assets/audio/sfx/card_deselect.wav"),
	"attack_melee": preload("res://assets/audio/sfx/attack_melee.wav"),
	"attack_ranged": preload("res://assets/audio/sfx/attack_ranged.wav"),
	"attack_fire": preload("res://assets/audio/sfx/attack_fire.wav"),
	"attack_frost": preload("res://assets/audio/sfx/attack_frost.wav"),
	"attack_poison": preload("res://assets/audio/sfx/attack_poison.wav"),
	"attack_lightning": preload("res://assets/audio/sfx/attack_lightning.wav"),
	"summon_reveal": preload("res://assets/audio/sfx/summon_reveal.wav"),
	"battle_start": preload("res://assets/audio/sfx/battle_start.wav"),
	"coin_reward": preload("res://assets/audio/sfx/coin_reward.wav"),
	"relic_reward": preload("res://assets/audio/sfx/relic_reward.wav"),
	"battle_victory": preload("res://assets/audio/sfx/battle_victory.wav"),
	"battle_defeat": preload("res://assets/audio/sfx/battle_defeat.wav"),
}
const SETTINGS_PATH := "user://deck_of_doom_audio.cfg"
const SFX_PLAYER_COUNT := 12
const MUTED_DB := -80.0

var music_volume := 0.38
var sfx_volume := 0.72
var muted := false
var current_track := ""
var music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _next_sfx_player := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_settings()
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.bus = "Master"
	add_child(music_player)
	for i in range(SFX_PLAYER_COUNT):
		var player := AudioStreamPlayer.new()
		player.name = "SfxPlayer%02d" % i
		player.bus = "Master"
		add_child(player)
		_sfx_players.append(player)

func set_music_track(track: String) -> void:
	if not MUSIC_TRACKS.has(track) or music_player == null:
		return
	if current_track == track and music_player.playing:
		return
	var stream: AudioStream = MUSIC_TRACKS[track]
	if stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	music_player.stop()
	music_player.stream = stream
	music_player.volume_db = _music_gain_db()
	music_player.play()
	current_track = track

func play_sfx(sound_id: String, pitch_scale: float = 1.0, gain_db: float = 0.0) -> void:
	if muted or sfx_volume <= 0.0 or not SFX_STREAMS.has(sound_id) or _sfx_players.is_empty():
		return
	var player: AudioStreamPlayer = _sfx_players[_next_sfx_player]
	_next_sfx_player = (_next_sfx_player + 1) % _sfx_players.size()
	player.stop()
	player.stream = SFX_STREAMS[sound_id]
	player.pitch_scale = clampf(pitch_scale, 0.5, 2.0)
	player.volume_db = maxf(MUTED_DB, _linear_to_db(sfx_volume) + gain_db)
	player.play()

func set_music_volume(value: float, persist: bool = true) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	if music_player != null:
		music_player.volume_db = _music_gain_db()
	if persist:
		_save_settings()

func set_sfx_volume(value: float, persist: bool = true) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	var gain := MUTED_DB if muted or sfx_volume <= 0.0 else _linear_to_db(sfx_volume)
	for player in _sfx_players:
		if player.playing:
			player.volume_db = gain
	if persist:
		_save_settings()

func set_muted(value: bool) -> void:
	muted = value
	if music_player != null:
		music_player.volume_db = _music_gain_db()
	if muted:
		for player in _sfx_players:
			player.stop()
	_save_settings()

func _music_gain_db() -> float:
	if muted or music_volume <= 0.0:
		return MUTED_DB
	return _linear_to_db(music_volume)

func _linear_to_db(value: float) -> float:
	return 20.0 * log(maxf(value, 0.0001)) / log(10.0)

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	music_volume = clampf(float(config.get_value("audio", "music_volume", music_volume)), 0.0, 1.0)
	sfx_volume = clampf(float(config.get_value("audio", "sfx_volume", sfx_volume)), 0.0, 1.0)
	muted = bool(config.get_value("audio", "muted", muted))

func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	config.set_value("audio", "muted", muted)
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		push_warning("Audio settings could not be saved.")
