extends Node2D

@onready var animated_sprite = $AnimatedSprite2D

func _process(_delta):
	# Check if we are pressing the button
	if Input.is_action_pressed("ui_accept"):
		animated_sprite.play("aim")
		
		# This will print "AIMING" over and over to the output panel
		print("AIMING")
	
	else:
		# The rest of the time, play idle
		animated_sprite.play("idle")
		
		# This will print "IDLE" over and over
		print("IDLE")
