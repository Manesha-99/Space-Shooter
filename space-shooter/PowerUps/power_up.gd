extends Node2D
class_name PowerUp

@export var powerupMoveSpeed := 50

func _physics_process(delta: float) -> void:
	position.y += delta*powerupMoveSpeed

func applyPowerUp(player:Player):
	pass

func _on_area_entered(area: Area2D) -> void:
	if area is Player:
		applyPowerUp(area)
		queue_free()


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
