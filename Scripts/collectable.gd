extends Area2D

var item_name: String = ""
@export var amount = 1

func _ready():

	body_entered.connect(_on_body_entered)
	
	
	if item_name != "":
		update_sprite()

func setup_item(name_from_spawner: String, amount_from_spawner: int):
	item_name = name_from_spawner
	amount = amount_from_spawner
	update_sprite()

func update_sprite():
	if not Global.ITEM_DATABASE.has(item_name):
		print("FEHLER: Item nicht gefunden'", item_name)
		return
		
	var icon_path = Global.ITEM_DATABASE[item_name]["bild_pfad"]
	

	if ResourceLoader.exists(icon_path):
		$Sprite2D.texture = load(icon_path)
	else:
		print("FEHLER: Bild nicht gefunden: ", icon_path)

func _on_body_entered(body):
	if body.is_in_group("player"):
		if Global.add_item_to_inventory(item_name, amount):
			print("Item hinzugefügt")
			queue_free()
		else:
			print("Inventar voll!")
