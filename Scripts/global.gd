

extends Node
var hunger = false
var signal_count = 0
signal inventory_updated
@onready var timer = $Timer

# Item fürs Inventar
var ITEM_DATABASE = {
	"health potion": {"bild_pfad": "res://Assets/items/Bottle1_2.png",
	"typ": "consumable"}
	,
	"brokkoli": {"bild_pfad": "res://Assets/items/brokkoli.png", 
	"typ": "consumable"}
	,
	"mushroom": {"bild_pfad": "res://Assets/items/mushroom.png",
	"typ": "consumable"}
	,
	"banane": {"bild_pfad": "res://Assets/items/banana.png",
	"typ": "consumable"}
	,
	"onion": {"bild_pfad": "res://Assets/items/onio.png",
	"typ": "consumable"}
	,
	"berries": {"bild_pfad": "res://Assets/items/berries.png",
	"typ": "consumable"}
	,
	"bean": {"bild_pfad": "res://Assets/items/bean.png",
	"typ": "consumable"}
	,
	# hier mehr Items hinzufügen
}

var MAX_INVENTORY_SLOTS = 8
var inventory = {}
var item_scene = preload("res://Scenes/collectable.tscn") 



var spawn_marker_name: String = ""
var place: String = ""
var Character_stats = {"health_cap": 100, "health": 100, "aura_cap": 45, "aura": 45}
var max_health = Character_stats["health_cap"]
var min_health = 0
var current_health = Character_stats["health"]
var max_aura = Character_stats["aura_cap"]
var min_aura = 0
var current_aura = Character_stats["aura"]



var current_level_node: Node = null

func _ready() -> void:
	
	Engine.max_fps = 60

func _process(_delta: float) -> void:
	starved()
	print(timer.time_left)

func register_current_level(level_node: Node):
	current_level_node = level_node
	print("Neues Level: ", current_level_node.name)

func add_item_to_inventory(item_name, amount):
	if not inventory.has(item_name) and inventory.size() >= MAX_INVENTORY_SLOTS:
		print("Inventar ist voll!")
		return false
	
	if inventory.has(item_name):
		inventory[item_name] += amount
	else:
		inventory[item_name] = amount
	
	print("Inventar aktualisiert: ", inventory)
	inventory_updated.emit()
	return true

func drop_item(item_name: String, drop_position: Vector2, game_scene: Node = null):
	if not inventory.has(item_name) or inventory[item_name] <= 0:
		print("Item '", item_name, "' nicht im Inventar!")
		return
	
	if game_scene == null:
		game_scene = get_tree().current_scene
	
	var item = item_scene.instantiate()
	item.item_name = item_name
	item.amount = 1
	item.position = drop_position
	
	game_scene.add_child(item)
	
	if item.has_method("update_sprite"):
		item.update_sprite()
	
	inventory[item_name] -= 1
	if inventory[item_name] <= 0:
		inventory.erase(item_name)
	
	inventory_updated.emit()
	print("Item gedroppt: ", item_name)


func spawn_item_in_world(item_name: String, drop_position: Vector2, game_scene: Node = null):
	if not ITEM_DATABASE.has(item_name):
		push_error("Item '", item_name, "' existiert nicht in ITEM_DATABASE!")
		return
	
	if game_scene == null:
		game_scene = get_tree().current_scene
	
	var item = item_scene.instantiate()
	
	item.setup_item(item_name, 1)
	item.global_position = drop_position
	
	game_scene.add_child(item)
	
	print("Item gespawnt: ", item_name, " bei Position ", drop_position)




func _on_timer_timeout() -> void:
	hunger = true
	
	signal_count += 1
	print("signal_count +1")
	print(signal_count)
func starved():
	
	if signal_count > 3: 
		SceneFade.fade_out()
		get_tree().change_scene_to_file("res://Scenes/death_screen.tscn")
	
func _on_item_ate():
	if timer.time_left > 30:
		signal_count -= 1
		#print("Motherfucker")
