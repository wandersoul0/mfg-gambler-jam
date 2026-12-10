extends Area2D

func _ready():
	input_pickable = true
	collision_layer = 1
	monitoring = true
	monitoring = false

func _input_event(viewport, event, shape_idx):
	print("EVENT: ", event)
