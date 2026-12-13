extends Node
signal reset
signal death
signal begin
signal success
var pause_toggle: bool = false
var player_health = 100.0
var game_active = false
var player_active = false
var brightness = 50
var masterVolume = 50
var musicVolume = 50
var score = 0
var tokens = 1
var active_mods = []
var chip_boost = 0
var speed_boost = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
