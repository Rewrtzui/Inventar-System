extends CanvasLayer
signal ate
@onready var grid_container = $GridContainer

func _ready():
	Global.inventory_updated.connect(_on_inventory_updated)
	_on_inventory_updated()
	
	var slots = grid_container.get_children()
	for i in range(slots.size()):
		var slot = slots[i]
		slot.gui_input.connect(_on_slot_clicked.bind(i))
	
	ate.connect(Global._on_item_ate)

func _process(_delta: float) -> void:
	pass#$GridContainer/slot1/Label.text = "1"#works only have to connect each slot to each label
func _on_inventory_updated():
	var slots = grid_container.get_children()
	
	for slot in slots:
		var texture_rect = slot.get_child(0)
		texture_rect.texture = null
	
	var slot_index = 0
	for item_name in Global.inventory.keys():
		if slot_index >= slots.size():
			break
		
		if Global.ITEM_DATABASE.has(item_name):
			var bild_pfad = Global.ITEM_DATABASE[item_name]["bild_pfad"]
			var texture_rect = slots[slot_index].get_child(0)
			var label = slots[slot_index].get_child(1)
			texture_rect.texture = load(bild_pfad)
			var amount = Global.inventory[item_name]
			if amount > 1:
				label.text = str(amount)
			if amount == 0:
							label.text = str(amount)
		slot_index += 1

func _on_slot_clicked(event: InputEvent, slot_index: int):
	if not event is InputEventMouseButton or not event.pressed:
		return
	
	var item_names = Global.inventory.keys()
	if slot_index >= item_names.size():
		return
	
	var item_name = item_names[slot_index]

	if event.button_index == MOUSE_BUTTON_RIGHT:
		use_item(item_name)

	elif event.button_index == MOUSE_BUTTON_LEFT:
		drop_item(item_name)

func use_item(item_name: String):
	print("Item benutzt: ", item_name)
	
	if item_name == "health_potion":
		Global.current_health = min(Global.current_health + 30, Global.max_health)
		print("HP: ", Global.current_health)
	elif item_name == "aura_potion":
		Global.current_aura = min(Global.current_aura + 20, Global.max_aura)
		print("Aura: ", Global.current_aura)
	elif item_name == "mushroom":
		add_time(5)
	elif item_name == "banana":
		add_time(5)
	elif item_name == "berries":
		add_time(5)
	elif item_name == "brokkoli":
		add_time(5)
	
	
	Global.inventory[item_name] -= 1
	if Global.inventory[item_name] <= 0:
		Global.inventory.erase(item_name)
	
	Global.inventory_updated.emit()

func drop_item(item_name: String):
	# Hole die Game-Scene (wo der Spieler ist)
	var game_scene = get_tree().current_scene
	
	# Hole Spieler-Position
	var player = game_scene.get_node("player")  # Passe den Namen an!
	if not player:
		print("Spieler nicht gefunden!")
		return
	
	# Droppe Item vor dem Spieler (z.B. 50 Pixel nach rechts)
	var drop_position = player.position + Vector2(50, 0)
	
	Global.drop_item(item_name, drop_position,)


func add_time(seconds_to_add: float):
	if not Global.timer.is_stopped():

		var new_duration = Global.timer.time_left + seconds_to_add
		
		
		Global.timer.start(new_duration)
		print("Time added! New remaining time: %.2f" % new_duration)
		ate.emit()
