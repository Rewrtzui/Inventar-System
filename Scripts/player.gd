



extends CharacterBody2D

var direction: Vector2 = Vector2(1,1)
var speed: int = 100
var is_attacking = false

var inventar: PackedScene = preload("res://Scenes/inventar.tscn")
var inventar_instance = null
@export var drop_items = ["health_potion", "axe"]

var Character_stats= Global.Character_stats
var max_health= Character_stats["health_cap"]
var min_health = 0
var current_health = Character_stats["health"]
var max_aura= Character_stats["aura_cap"]
var min_aura= 0
var current_aura = Character_stats["aura"]

var footstep_sound_sets = {
	"outside": [],
	"inside": [],
}

var footstep_counters = {
	"outside": 0,
	"inside": 0,
}
var idle_timer = 0.0
var last_direction = Vector2.DOWN

func _ready() -> void:
	
	if Global.spawn_marker_name != "":
		spawn_at_marker()
	
	footstep_sound_sets["outside"].append(preload("res://Audio/SFX/Footsteps_Walk_Grass_Mono_01.wav"))
	footstep_sound_sets["outside"].append(preload("res://Audio/SFX/Footsteps_Walk_Grass_Mono_02.wav"))
	
	footstep_sound_sets["inside"].append(preload("res://Audio/SFX/Footsteps_Wood_Walk_01.wav"))
	footstep_sound_sets["inside"].append(preload("res://Audio/SFX/Footsteps_Wood_Walk_02.wav"))
	#kann neue hinzufügen wenn ich möchtew
	
	$AnimatedSprite2D.animation_finished.connect(_on_animation_finished)

func _physics_process(delta: float) -> void:
	healing_order()
	handle_attack_input()
	dying()
	
	
	if not is_attacking:
		direction = Input.get_vector("left", "right", "up", "down")
		velocity = direction * speed
		
		if velocity.length() > 0:
			idle_timer = 0.0
			last_direction = direction.normalized()
			play_walking_animation()
			footstep_sound() 
		else:
			idle_timer += delta
			if idle_timer >= 5.0:
				play_special_idle_animation()
			else:
				play_idle_animation()
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()

func play_walking_animation():
	$AnimatedSprite2D.play()
	if direction.x != 0:
		$AnimatedSprite2D.animation = 'walking_left'
		$AnimatedSprite2D.flip_h = direction.x > 0
		
	else:
		$AnimatedSprite2D.animation = 'walking_up' if direction.y < 0 else 'walking_down'
		$AnimatedSprite2D.flip_h = false

func play_idle_animation():
	if abs(last_direction.x) > abs(last_direction.y):
		if last_direction.x > 0:
			$AnimatedSprite2D.animation = "idle_right"
		else:
			$AnimatedSprite2D.animation = "idle_left"
	else:
		if last_direction.y > 0:
			$AnimatedSprite2D.animation = "idle_front"
		else:
			$AnimatedSprite2D.animation = "idle_back"
	
	$AnimatedSprite2D.flip_h = false
	$AnimatedSprite2D.play()

func play_special_idle_animation():
	play_idle_animation()



func footstep_sound():

	var current_place = Global.place
	
	if not footstep_sound_sets.has(current_place):
		return 
	var sounds_to_play = footstep_sound_sets[current_place]
	var current_index = footstep_counters[current_place]
	
	if sounds_to_play.is_empty():
		return
	
	if not $AudioStreamPlayer2D.playing:
		$AudioStreamPlayer2D.stream = sounds_to_play[current_index]
		$AudioStreamPlayer2D.play()
		
		footstep_counters[current_place] = (current_index + 1) % sounds_to_play.size()

func handle_attack_input():
	if Input.is_action_just_pressed("attack") and not is_attacking:
		is_attacking = true
		
		if abs(last_direction.x) > abs(last_direction.y):
			$AnimatedSprite2D.play("attack_left")
			$AnimatedSprite2D.flip_h = (last_direction.x > 0)
			
			#if last_direction.x > 0:
				#print("attack right (flipped)")
			#else:
				#print("attack left")
				
		else:
			$AnimatedSprite2D.flip_h = false
			if last_direction.y > 0:
				$AnimatedSprite2D.play("attack_front")
			else:
				$AnimatedSprite2D.play("attack_back")

func _on_animation_finished():
	var current_anim = $AnimatedSprite2D.animation
	
	if current_anim.begins_with("attack_"):
		is_attacking = false
		play_idle_animation()
		
func hit_detect():
	if is_attacking:
		$AnimatedSprite2D/attackcollision/CollisionShape2D.disabled = false
		#if $AnimatedSprite2D/attackcollision/CollisionShape2D.disabled == false:
			#print("enabled")
	else:
		$AnimatedSprite2D/attackcollision/CollisionShape2D.disabled = true
	
func spawn_at_marker():
	call_deferred("position_player_at_marker", Global.spawn_marker_name)
	Global.spawn_marker_name = ""

func position_player_at_marker(marker_name):
	var marker = get_tree().get_root().find_child(marker_name, true, false)
	
	if marker:
		# Teleportiere Player zum Marker
		global_position = marker.global_position
		#print("Spawned at marker: ", marker_name)
	#else:
		#print("Warning: Marker not found: ", marker_name)
		
func healing_order():
	if Input.is_action_just_pressed("item interaction"):
		Global.current_health -= 30 # - um zu testen
		Global.current_aura -= 12
		
		if Global.current_health < Global.min_health:
			Global.current_health = Global.min_health
		
		if Global.current_health > Global.max_health:
			Global.current_health = Global.max_health
			
		print("Current Health: ", Global.current_health, "/", Global.max_health)

func changing_to_death_screen():
	get_tree().change_scene_to_file("res://Scenes/death_screen.tscn")


func dying():
	if Global.current_health == min_health:
		var random_item = drop_items.pick_random()
		print(random_item)
		
		call_deferred("changing_to_death_screen")
		print("died")

func inventar_call():
	if Input.is_action_just_pressed("inventar"):
		
		if is_instance_valid(inventar_instance):
			inventar_instance.queue_free()
			inventar_instance = null 
			print("Inventory closed")
		else:
			inventar_instance = inventar.instantiate()
			add_child(inventar_instance) 
			print("Inventory opened")



#test area
