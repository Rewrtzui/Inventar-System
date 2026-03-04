extends ProgressBar

@onready var parent = get_parent()

func _ready():
	min_value = parent.min_health
	max_value = parent.max_health
	value = parent.health
	parent.took_damage.connect(_on_parent_took_damage)
	
	print("HealthBar initialized for: ", parent.name)
	print("Health range: ", min_value, " to ", max_value)


func _on_parent_took_damage(health):
	print("Signal received! New health: ", health)
	
	value = health
	
	if health < max_value and health > min_value:
		visible = true
	else:
		visible = false
