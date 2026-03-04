extends Node2D

var inventar: PackedScene = preload("res://Scenes/inventar.tscn")
var inventar_instance = null

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("inventar"):
		if is_instance_valid(inventar_instance):
			inventar_instance.queue_free()
			inventar_instance = null 
			print("Inventory closed")
		else:
			inventar_instance = inventar.instantiate()
			add_child(inventar_instance) 
			print("Inventory opened")



func _ready() -> void:
	
	SceneFade.fade_in()
	Global.place = "outside"
	Global.register_current_level(self)
func _on_area_2d_body_entered(body) -> void:
	print(body)
	
	if body is CharacterBody2D:
		Global.spawn_marker_name = "SpawnPointDoor"
		
		print("exiting...")
		call_deferred("change_scene")

func change_scene():
	SceneFade.fade_out()
	await SceneFade.fade_complete
	get_tree().change_scene_to_file("res://Scenes/interior_house.tscn")
	print("exited")


func _on_collectable_body_entered(_body) -> void:
		Global.add_item_to_inventory("axe", 1)
		print("collected")
		$Collectable.queue_free()

		
