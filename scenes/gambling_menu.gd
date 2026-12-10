extends Control
@onready var lever = $slotMachineMain/lever
@onready var plate1 = $slotMachineMain/slotPlate1
@onready var plate2 = $slotMachineMain/slotPlate2
@onready var plate3 = $slotMachineMain/slotPlate3
@onready var iconSlot1 = $slotMachineMain/slot1icon/SubViewport/slotIcon1
@onready var iconSlot2 = $slotMachineMain/slot2icon/SubViewport/slotIcon2
@onready var iconSlot3 = $slotMachineMain/slot3icon/SubViewport/slotIcon3
@onready var spinEffect1 = $slotMachineMain/spinEffect1
@onready var spinEffect2 = $slotMachineMain/spinEffect2
@onready var spinEffect3 = $slotMachineMain/spinEffect3
var mods: Array[String] = ["blank", "Up The Ante", "Supercharged", "Sunk Costs Fallacy", "Loaded Dice","All In", "8-Ball", "Death Multiplier","Drill Boost"]
var mod_anims: Array[String] = ["blank", "weight", "lightning", "clover","dice","heart","8-ball","skull","arrow"]
var mod1
var mod2
var mod3
var icon1
var icon2
var icon3
var tween:Tween
var spin_active = false

func _ready() -> void:
	iconSlot1.play("blank")
	iconSlot2.play("blank")
	iconSlot3.play("blank")
	spinEffect1.play("blank")
	spinEffect2.play("blank")
	spinEffect3.play("blank")

func _process(delta: float) -> void:
	pass
	
func gamble():
	if spin_active == false:
		spin_active = true
		#choose mods and set their respective anims beforehand whenever you spin
		var index1: int = randi_range(1, mods.size()-1)
		mod1 = mods[index1]
		icon1 = mod_anims[index1]
		var index2: int = randi_range(1, mods.size()-1)
		mod2 = mods[index2]
		icon2 = mod_anims[index2]
		var index3: int = randi_range(1, mods.size()-1)
		mod3 = mods[index3]
		icon3 = mod_anims[index3]
		
		lever.play("pull")
		await get_tree().create_timer(0.2).timeout
		spinEffect1.play("spin")
		spinEffect2.play("spin")
		spinEffect3.play("spin")
		tween = create_tween()
		tween.tween_property(iconSlot1, "position:y", 14.5, 0.13).as_relative()
		await tween.finished
		iconSlot1.play("blank")
		iconSlot1.position.y -=14.5
		tween = create_tween()
		tween.tween_property(iconSlot2, "position:y", 14.5, 0.13).as_relative()
		await tween.finished
		iconSlot2.play("blank")
		iconSlot2.position.y -=14.5
		tween = create_tween()
		tween.tween_property(iconSlot3, "position:y", 14.5, 0.13).as_relative()
		await tween.finished
		iconSlot3.play("blank")
		iconSlot3.position.y -=14.5

		await get_tree().create_timer(1).timeout
		iconSlot1.position.y -= 14.5
		iconSlot1.play(icon1)
		tween = create_tween()
		tween.tween_property(iconSlot1, "position:y", 14.5, 0.13).as_relative()
		
		await get_tree().create_timer(0.5).timeout
		iconSlot2.position.y -= 14.5
		iconSlot2.play(icon2)
		tween = create_tween()
		tween.tween_property(iconSlot2, "position:y", 14.5, 0.13).as_relative()
		
		await get_tree().create_timer(0.5).timeout
		iconSlot3.position.y -= 14.5
		iconSlot3.play(icon3)
		var tween: Tween = create_tween()
		tween.tween_property(iconSlot3, "position:y", 14.5, 0.13).as_relative()
		await tween.finished
		spinEffect1.stop()
		spinEffect1.play("blank")
		spinEffect2.stop()
		spinEffect2.play("blank")
		spinEffect3.stop()
		spinEffect3.play("blank")
		spin_active = false
