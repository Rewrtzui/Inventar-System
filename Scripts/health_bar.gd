extends ProgressBar

var last_health = 0  # Speichere letzte Health

func _ready():
	min_value = Global.min_health
	max_value = Global.max_health
	value = Global.current_health
	last_health = Global.current_health
	visible = true
	print("HealthBar initialized: ", min_value, " to ", max_value)

func _process(_delta):
	# Nur updaten wenn sich Health geändert hat
	if Global.current_health != last_health:
		value = Global.current_health
		last_health = Global.current_health
		print("Health updated: ", value, "/", max_value)  # DEBUG
	
	# Sichtbarkeit
	#if Global.current_health < Global.max_health and Global.current_health > Global.min_health:
		#visible = true
	#else:
		#visible = false
