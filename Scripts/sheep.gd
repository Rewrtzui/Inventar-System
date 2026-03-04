extends CharacterBody2D
signal took_damage(new_health)
@onready var level: Node = get_parent()

@export var health = 100 
@export var drop_items = ["mushroom", "brokkoli", "bean", "onion", "health potion", "berries", "banane"]
@export var drop_chance = 0.7
var min_health:int = 0
var max_health:int  = 100



func _ready():
	pass
	#print("Enemy spawned with ", health, " HP")

func _physics_process(_delta: float) -> void:
	take_damage(1)
	#function of semding signal that returns damage and putting it into take_damage
	
func take_damage(amount: int):
	health -= amount
	print(health)
	took_damage.emit(health)
	if health < min_health:
		die()
	
func die():
	#print("Enemy died at ", global_position)
	
	if randf() <= drop_chance:
		var random_item = drop_items.pick_random() 
		Global.spawn_item_in_world(random_item, global_position, level)
	
	queue_free()
