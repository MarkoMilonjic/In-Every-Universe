extends Node

var default_volumes: Dictionary = {}
var is_initialized: bool = false

# This initializes your volume dictionary safely at runtime
func _initialize_audio_nodes() -> void:
	if is_initialized:
		return
		
	var bg_bird = get_node_or_null("BgBird")
	var bg_wind = get_node_or_null("BgWind")
	var bg_music = get_node_or_null("BgMusic")
	
	# Verify that the nodes actually exist in the scene tree to prevent crashes
	if bg_bird and bg_wind and bg_music:
		default_volumes[bg_bird] = bg_bird.volume_db
		default_volumes[bg_wind] = bg_wind.volume_db
		default_volumes[bg_music] = bg_music.volume_db
		is_initialized = true
	else:
		push_error("Music Manager could not find its AudioStreamPlayer child nodes!")

# Call this from your GameManager or Main Menu to kick off the audio layers
func play_all_audio() -> void:
	_initialize_audio_nodes()
	
	for node_name in ["BgBird", "BgWind", "BgMusic"]:
		var player = get_node_or_null(node_name)
		if player and not player.playing:
			# If for some reason initialization was skipped, fallback to 0.0 dB
			player.volume_db = default_volumes.get(player, 0.0)
			player.play()

# Fades out all ambient layers and music together at the game ending
func fade_out_all(duration: float = 3.0) -> void:
	_initialize_audio_nodes()
	var tween = create_tween().set_parallel(true)
	
	for node_name in ["BgBird", "BgWind", "BgMusic"]:
		var player = get_node_or_null(node_name)
		if player and player.playing:
			tween.tween_property(player, "volume_db", -80.0, duration)
			
	tween.chain().tween_callback(stop_all_audio)

func stop_all_audio() -> void:
	for node_name in ["BgBird", "BgWind", "BgMusic"]:
		var player = get_node_or_null(node_name)
		if player:
			player.stop()
