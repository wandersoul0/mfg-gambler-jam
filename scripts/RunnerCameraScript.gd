extends Camera2D
@onready var player = $"../player"

func _process(delta: float) -> void:
	position = player.position;
