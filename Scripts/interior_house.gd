extends Node2D
var place = "indoor"
func _ready() -> void:
	Global.place = "inside"
	print (Global.place)

func _on_area_2d_body_entered(body) -> void:
	print(body)
	if body is CharacterBody2D:
		Global.spawn_marker_name = "SpawnPointOutsideDoor"
		print("exiting...")
		call_deferred("change_scene")

func change_scene():
	SceneFade.fade_out()
	await SceneFade.fade_complete
	get_tree().change_scene_to_file("res://Scenes/game.tscn")
	print("exited")
