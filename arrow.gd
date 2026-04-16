extends Area2D

var velocity: Vector2 = Vector2.ZERO
var speed: float = 5000.0
var gravity_pull: float = 980.0
var has_hit: bool = false

# --- NEW VARIABLE ---
var is_fired: bool = false # Is the arrow flying?

func _ready():
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	# --- MODIFIED ---
	# Only move if we've been fired AND haven't hit anything
	if not is_fired or has_hit:
		return

	# --- MANUAL MOVEMENT ---
	velocity.y += gravity_pull * delta
	global_position += velocity * delta
	rotation = velocity.angle()


func _on_body_entered(body):
	handle_hit(body)

func handle_hit(body):
	if has_hit:
		return
	has_hit = true
	
	# --- NO CHANGE HERE ---
	if body is Node2D:
		get_parent().remove_child(self)
		body.add_child(self)
		global_transform = global_transform

# --- MODIFIED 'fire' FUNCTION ---
func fire(launch_direction: Vector2, launch_power_multiplier: float):
	# --- NEW LOGIC: DETACH FROM PARENT (ArrowSpawn) ---
	
	# 1. Store global transform
	var current_global_transform = global_transform
	
	# --- FIX: Get the tree *before* removing the child ---
	var tree = get_tree()
	
	# 2. Reparent to the main scene tree
	get_parent().remove_child(self)
	
	# --- Use the stored 'tree' variable ---
	tree.root.add_child(self)
	
	# 3. Restore global transform
	global_transform = current_global_transform
	
	# --- END FIX ---
	
	# Set velocity and flag
	velocity = launch_direction * speed * launch_power_multiplier
	is_fired = true
	
	# Set initial rotation
	rotation = velocity.angle()
