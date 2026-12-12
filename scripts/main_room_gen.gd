extends Node2D

@export var room_scenes: Array[PackedScene] = []
@export var rooms_to_spawn: int = 75
@export var room_offset: Vector2 = Vector2(648, 0)
var active_rooms: Array[Node2D] = []

@onready var start_room: Node2D = $baseRoom

func _ready() -> void:
	generate_level()

func generate_level() -> void:
	clear_rooms()
	if room_scenes.is_empty():
		return

	var next_position: Vector2 = start_room.position + room_offset

	for i in range(rooms_to_spawn):
		var random_scene: PackedScene = room_scenes.pick_random()
		var next_room: Node2D = random_scene.instantiate()
		
		add_child(next_room)
		next_room.position = next_position
		active_rooms.append(next_room)
		
		next_position += room_offset
		
func clear_rooms() -> void:
	for room in active_rooms:
		if is_instance_valid(room):
			room.queue_free()
	active_rooms.clear()
