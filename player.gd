extends Node2D

@export var arrow_scene: PackedScene

@onready var power_bar: Control = %PowerBar
@onready var animated_sprite: AnimatedSprite2D = %AnimatedSprite2D
@onready var arrow_spawn: Node2D = %ArrowSpawn

var is_charging: bool = false
var _current_arrow: Area2D = null # Variable to hold the spawned arrow

func _ready():
	if not power_bar.is_connected("power_selected", handle_power_signal):
		power_bar.connect("power_selected", handle_power_signal)
		
	power_bar.hide()
	animated_sprite.play("idle")
	# We don't hide ArrowSpawn anymore, as it's just a position
	# arrow_spawn.hide() # REMOVE THIS

func _process(delta):
	# A. Player JUST PRESSED spacebar
	if Input.is_action_just_pressed("ui_accept"):
		if animated_sprite.animation == "idle":
			is_charging = true
			power_bar.show()
			power_bar.start_charging()
			animated_sprite.play("aim")
			
			# --- NEW LOGIC: SPAWN THE ARROW NOW ---
			spawn_arrow_at_spawn_point()
			# arrow_spawn.show() # REMOVE THIS

	# B. Player JUST RELEASED spacebar
	if Input.is_action_just_released("ui_accept"):
		if is_charging:
			is_charging = false
			power_bar.select_power() 
			animated_sprite.play("idle")
			
			# If we released too early or something went wrong
			if _current_arrow == null:
				# arrow_spawn.hide() # REMOVE THIS
				pass # Just go to idle

# --- This function no longer fires, it just passes the power level ---
func handle_power_signal(power_level: int):
	# Check if we are still "aiming"
	if animated_sprite.animation != "aim":
		await get_tree().create_timer(0.5).timeout
		power_bar.hide()
		# If we have an arrow, but didn't fire, destroy it
		if _current_arrow:
			_current_arrow.queue_free()
			_current_arrow = null
		return

	# --- NEW LOGIC: FIRE THE ARROW WE ALREADY SPAWNED ---
	if _current_arrow:
		# (power, min_power, max_power, min_multiplier, max_multiplier)
		var power_multiplier = remap(power_level, 0, 4, 0.2, 1.0) 
		var direction = Vector2.RIGHT.rotated(arrow_spawn.global_rotation)
		
		# Tell the arrow to fire itself
		_current_arrow.fire(direction, power_multiplier)
		_current_arrow = null # We've fired it, so forget about it
	
	await get_tree().create_timer(0.5).timeout
	power_bar.hide()


# --- This function is now ONLY for spawning ---
func spawn_arrow_at_spawn_point():
	if not arrow_scene:
		print("ERROR: Arrow scene not set on player.")
		return
	if not arrow_spawn:
		print("ERROR: ArrowSpawn node not found.")
		return

	# Create the projectile
	_current_arrow = arrow_scene.instantiate()
	
	# Add it as a child of the ArrowSpawn node
	# This makes it "stick" to the player's hand/bow
	arrow_spawn.add_child(_current_arrow)
	
	# Set its position and rotation to be 0,0 relative to the spawn point
	_current_arrow.position = Vector2.ZERO
	_current_arrow.rotation = 0
