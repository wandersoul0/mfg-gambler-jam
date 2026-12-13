extends Control
@onready var lever = $slotMachineMain/lever
@onready var spinSound = $"../sound/slotSpin"
@onready var plate1 = $slotMachineMain/slotPlate1
@onready var plate2 = $slotMachineMain/slotPlate2
@onready var plate3 = $slotMachineMain/slotPlate3
@onready var iconSlot1 = $slotMachineMain/slot1icon/SubViewport/slotIcon1
@onready var iconSlot2 = $slotMachineMain/slot2icon/SubViewport/slotIcon2
@onready var iconSlot3 = $slotMachineMain/slot3icon/SubViewport/slotIcon3
@onready var modTitle1 = $modDescriptionTitle1
@onready var modTitle2 = $modDescriptionTitle2
@onready var modTitle3 = $modDescriptionTitle3
@onready var modDescriptionIcon1 = $modIcon1
@onready var modDescriptionIcon2 = $modIcon2
@onready var modDescriptionIcon3 = $modIcon3
@onready var modDescription1 = $modDescription1
@onready var modDescription2 = $modDescription2
@onready var modDescription3 = $modDescription3
@onready var spinEffect1 = $slotMachineMain/spinEffect1
@onready var spinEffect2 = $slotMachineMain/spinEffect2
@onready var spinEffect3 = $slotMachineMain/spinEffect3
var mods: Array[String] = ["blank", "Up The Ante", "Supercharged", "Sunk Costs Fallacy", "Loaded Dice","All In", "8-Ball", "Death Multiplier"]
var mod_anims: Array[String] = ["blank", "weight", "lightning", "clover","dice","heart","8-ball","skull"]
var mod_descriptions: Array[String] = ["",
"You have an increased top speed, but slowing down or changing direction is more difficult.",
"Gunshots are less powerful, but you get 3 of them",
"Every round you play after getting this modifier without rerolling increases the amount of betting chips you earn each round, but decreases movement speed.",
"Jumping gives a random vertical boost and ground-pounding slams down at a random speed.",
"Dash speed and distance are increased, but you lose all air control until you touch the ground.",
"Dash distance is slightly increased while its' vertical boost is severly decreased.",
"Every round you play after getting this modifier without rerolling increases your movement speed."]
var mod1
var mod2
var mod3
var icon1
var icon2
var icon3
var description1
var description2
var description3
var index1
var index2
var index3
var tween:Tween
var spin_active = false

func _ready() -> void:
	iconSlot1.play("blank")
	iconSlot2.play("blank")
	iconSlot3.play("blank")
	spinEffect1.play("blank")
	spinEffect2.play("blank")
	spinEffect3.play("blank")
	modDescriptionIcon1.play("blank")
	modDescriptionIcon2.play("blank")
	modDescriptionIcon3.play("blank")
	modTitle1.text = ""
	modTitle2.text = ""
	modTitle3.text = ""
	modDescription1.text = ""
	modDescription2.text = ""
	modDescription3.text = ""

func _process(delta: float) -> void:
	pass
	
func gamble():
	if spin_active == false and is_visible_in_tree() and global.tokens > 0:
		spin_active = true
		global.tokens -= 1
		#choose mods and set their respective anims beforehand whenever you spin
		index1 = randi_range(1, mods.size()-1)
		mod1 = mods[index1]
		icon1 = mod_anims[index1]
		description1 = mod_descriptions[index1]
		index2 = randi_range(1, mods.size()-1)
		mod2 = mods[index2]
		icon2 = mod_anims[index2]
		description2 = mod_descriptions[index2]
		index3 = randi_range(1, mods.size()-1)
		mod3 = mods[index3]
		icon3 = mod_anims[index3]
		description3 = mod_descriptions[index3]
		
		modTitle1.text = ""
		modTitle2.text = ""
		modTitle3.text = ""
		modDescription1.text = ""
		modDescription2.text = ""
		modDescription3.text = ""
		modDescriptionIcon1.play("blank")
		modDescriptionIcon2.play("blank")
		modDescriptionIcon3.play("blank")
		
		lever.play("pull")
		spinSound.play()
		await get_tree().create_timer(0.2).timeout
		spinEffect1.play("spin")
		spinEffect2.play("spin")
		spinEffect3.play("spin")
		tween = create_tween()
		tween.tween_property(iconSlot1, "position:y", 14.5, 0.13).as_relative()
		await tween.finished
		iconSlot1.play("blank")
		iconSlot1.position.y -=43.5
		tween = create_tween()
		tween.tween_property(iconSlot2, "position:y", 14.5, 0.13).as_relative()
		await tween.finished
		iconSlot2.play("blank")
		iconSlot2.position.y -=43.5
		tween = create_tween()
		tween.tween_property(iconSlot3, "position:y", 14.5, 0.13).as_relative()
		await tween.finished
		iconSlot3.play("blank")
		iconSlot3.position.y -=43.5

		await get_tree().create_timer(1).timeout
		iconSlot1.play(icon1)
		tween = create_tween()
		tween.tween_property(iconSlot1, "position:y", 29, 0.13).as_relative()
		await tween.finished
		modTitle1.text = str(mod1)
		modDescription1.text = str(description1)
		modDescriptionIcon1.play(icon1)
		
		
		await get_tree().create_timer(0.5).timeout
		iconSlot2.play(icon2)
		tween = create_tween()
		tween.tween_property(iconSlot2, "position:y", 29, 0.13).as_relative()
		await tween.finished
		modTitle2.text = str(mod2)
		modDescription2.text = str(description2)
		modDescriptionIcon2.play(icon2)
		
		await get_tree().create_timer(0.5).timeout
		iconSlot3.play(icon3)
		tween = create_tween()
		tween.tween_property(iconSlot3, "position:y", 29, 0.13).as_relative()
		await tween.finished
		modTitle3.text = str(mod3)
		modDescription3.text = str(description3)
		modDescriptionIcon3.play(icon3)
		
		spinEffect1.stop()
		spinEffect1.play("blank")
		spinEffect2.stop()
		spinEffect2.play("blank")
		spinEffect3.stop()
		spinEffect3.play("blank")
		spin_active = false
		
		global.active_mods.append(mod1)
		global.active_mods.append(mod2)
		global.active_mods.append(mod3)
		
		var lines: Array[String] = []
	
		for mod in global.active_mods:
			var count: int = global.active_mods.count(mod)
			if count > 0:
				lines.append("x%d     %s" % [count, mod])
		$"../allActiveModsScreen/modDescriptionTitle1".text = "\n".join(lines)
