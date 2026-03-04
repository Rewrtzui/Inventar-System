extends CanvasLayer
@onready var timer = %Timer
var signal_count = 0
func _ready() -> void:
	$Label.text = "not hungry"
	
func _process(_delta: float) -> void:
	hunger()
	
	
func hunger():
	if Global.hunger == true:
		$Label.text = "You are feeling quite ravished!\nGo get some food"
		
		if timer.is_stopped():
			timer.start()
			
	else:
		if $Label.text != "":
			$Label.text = ""
			print("empty")
			timer.stop() # Zur Sicherheit den Timer stoppen falls er noch läuft





func _on_timer_timeout() -> void:
	print("gone")
	Global.hunger = false

	



#if timer is for example 100 seconds could i give each food a value and if for exmaple it reaches 30 so it adds 30 percent of the 100 sec timer to the timer?But cannot go over 100% maybe message of your
#satisified or anything
