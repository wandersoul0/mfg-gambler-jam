extends Control
@onready var world_env = get_node_or_null("/root/main/WorldEnv")
@onready var pressed_sound = get_node("/root/main/UI/mainMenu/sound/buttonClick1")
@onready var player = get_node_or_null("/root/main/player")
@onready var room_gen = $"../.."
@onready var titleScreen = $titleScreen
@onready var pauseMenu = $pauseMenu
@onready var optionsMenu = $options
@onready var startScreen = $startScreen
@onready var endScreen = $endScreen
@onready var gamblingScreen = $gamblingMenu
@onready var musicVolumeSlider = $options/musicVolume
@onready var masterVolumeSlider = $options/masterVolume
@onready var menuMusic = $sound/menuMusic
@onready var gamblingMusic = $sound/gamblingMusic
@onready var roundTimer = $roundTimer
@onready var roundTimeLabel = get_node_or_null("/root/main/UI/roundTime")
@onready var allActiveMods = $allActiveModsScreen
@onready var howToPlayScreen = $tutorialScreen
signal any_input_pressed
var show_toggle := true
var first_play := true

func _ready() -> void:
	show()
	howToPlayScreen.hide()
	titleScreen.show()
	pauseMenu.hide()
	optionsMenu.hide()
	gamblingScreen.hide()
	endScreen.hide()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	menuMusic.play()
	await get_tree().create_timer(0.5).timeout
	await any_input_pressed
	pressed_sound.play()
	var tween := create_tween()
	tween.tween_property(startScreen, "modulate:a", 0.0, 0.5)
	await tween.finished
	startScreen.modulate.a = 1.0
	startScreen.hide()

func _process(_delta: float) -> void:
	_update_audio_bus("Master", masterVolumeSlider.value, 50.0)
	_update_audio_bus("Music", musicVolumeSlider.value, 90.0)
	if Input.is_action_just_pressed("esc"):
		toggle_pause()
	roundTimeLabel.text = str(int(roundTimer.time_left))
	
			
func toggle_pause() -> void:
	if global.game_active:
		global.pause_toggle = !global.pause_toggle
		"music_player1.stream_paused = !music_player1.stream_paused
		music_player2.stream_paused = !music_player2.stream_paused"
		if global.pause_toggle == true:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			Engine.time_scale = 0.0
			pauseMenu.show()
			if not visible:
				show_toggle = false
				show()
		else:
			Engine.time_scale = 1.0
			pauseMenu.hide()
			if not show_toggle:
				show_toggle = true
				hide()
			await get_tree().process_frame

func _update_audio_bus(bus_name: String, value: float, divisor: float) -> void:
	var bus_idx := AudioServer.get_bus_index(bus_name)
	if bus_idx != -1:
		var linear_volume := value / divisor
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(linear_volume))

func _on_options_pressed() -> void:
	optionsMenu.show()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_return_pressed() -> void:
	titleScreen.show()

func _on_return_to_main_screen_button_pressed() -> void:
	menuMusic.play()
	gamblingMusic.stop()
	global.pause_toggle = false
	Engine.time_scale = 1.0
	global.game_active = false
	pauseMenu.hide()
	optionsMenu.hide()
	endScreen.hide()
	titleScreen.show()
	gamblingScreen.hide()
	howToPlayScreen.hide()
	show()

func _on_unpause_pressed() -> void:
	toggle_pause()

func _on_return_3_pressed() -> void:
	optionsMenu.hide()

func _on_check_box_pressed() -> void:
	pass

func _on_home_screen_play_pressed():
	titleScreen.hide()
	if first_play:
		first_play = false
		_on_play_2_pressed()
	else:
		menuMusic.stop()
		gamblingMusic.play()
		gamblingScreen.show()
	
func _on_play_2_pressed() -> void:
	menuMusic.stop()
	gamblingMusic.stop()
	room_gen.generate_level()
	player.position = Vector2(576,324)
	player.is_dashing = false
	player.velocity.x = 0
	player.velocity.y = 0
	global.player_active = true
	global.game_active = true
	gamblingScreen.hide()
	player.updateMods()
	hide()
	roundTimer.start()

func _on_lever_button_pressed() -> void:
	gamblingScreen.gamble()
	
func die():
	show()
	endScreen.show()
	global.score = int(player.position.x - 576)
	var earned_tokens = clampi((int((global.score - 3500)/500)+ global.chip_boost), 0, 100000000)
	$"endScreen/tokens earned".text = "Tokens Earned: " + str(earned_tokens)
	$endScreen/score.text = "Score: " + str(int(global.score/100))
	$"endScreen/time survived".text = "Time Survived: " + str(int(60-roundTimer.time_left))
	roundTimer.stop()
	global.tokens += earned_tokens
	global.player_active = false
	global.game_active = false
	if "Sunk Costs Fallacy" in global.active_mods:
		global.chip_boost +=1



func _on_return_to_slot_machine_button_pressed() -> void:
	global.pause_toggle = false
	Engine.time_scale = 1.0
	global.game_active = false
	pauseMenu.hide()
	optionsMenu.hide()
	endScreen.hide()
	titleScreen.hide()
	gamblingMusic.play()
	gamblingScreen.show()
	show()

func _on_round_timer_timeout() -> void:
	die()


func _show_alol_active_mods() -> void:
	gamblingScreen.hide()
	allActiveMods.show()


func _on_return_5_pressed() -> void:
	gamblingScreen.show()
	allActiveMods.hide()


func _on_clear_all_mods_pressed() -> void:
	if global.tokens >= 5:
		global.tokens -= 5
		global.active_mods.clear()
		$allActiveModsScreen/modDescriptionTitle1.text = ""

func _on_how_to_play_pressed() -> void:
	titleScreen.hide()
	howToPlayScreen.show()
