extends Control

# This signal is a "broadcast" that the Player will listen for
signal power_selected(power: int)

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

# 5 frames total (0, 1, 2, 3, 4)
const MAX_FRAME = 4 
const MIN_FRAME = 0

var is_charging: bool = false

# We use _physics_process to check the animation state
func _physics_process(_delta):
	if not is_charging:
		return # Do nothing if we aren't charging

	# This checks if the animation has finished playing
	if not animated_sprite_2d.is_playing():
		# It finished playing forward, so play it backward
		if animated_sprite_2d.frame == MAX_FRAME:
			animated_sprite_2d.play_backwards()
		# It finished playing backward, so play it forward
		elif animated_sprite_2d.frame == MIN_FRAME:
			animated_sprite_2d.play()

# --- Public Functions (called by the Player) ---

# This is called by the Player when space is pressed
func start_charging():
	is_charging = true
	animated_sprite_2d.frame = MIN_FRAME # Reset to 0
	animated_sprite_2d.play()          # Start playing forward

# This is called by the Player when space is released
func select_power():
	if not is_charging:
		return # Avoid firing twice
		
	is_charging = false
	animated_sprite_2d.pause() # Stop the animation
	
	var selected_power = animated_sprite_2d.frame
	
	# Broadcast the signal with the final power level!
	power_selected.emit(selected_power)


func _on_power_selected(power: int) -> void:
	pass # Replace with function body.


func handle_power_signal(power: int) -> void:
	pass # Replace with function body.
