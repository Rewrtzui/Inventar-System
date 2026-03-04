extends Node

func _ready() -> void:
	SceneFade.fade_in()
func _process(_delta: float) -> void:
	pass

func _on_button_pressed() -> void:
	Global.spawn_marker_name = "SpawnPointBed"  
	print("Setting spawn marker: ", Global.spawn_marker_name)
	call_deferred("change_scene") 

func change_scene():
	Global.current_health = Global.max_health
	get_tree().change_scene_to_file("res://Scenes/interior_house.tscn")
	print("Changed scene to interior_house")
