extends Enemy

@export var rotationRate := 40

func _process(delta: float) -> void:
	rotate(deg_to_rad(rotationRate)*delta)
	#if playerInArea != null:
		#print("Dealing Damage to the player!")
		#playerInArea.damage(1)
