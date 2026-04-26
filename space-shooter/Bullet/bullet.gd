extends Area2D

var pBulletEffect := preload("res://Bullet/bullet_effect.tscn")

var speed: float = 500

func _physics_process(delta: float) -> void:
	position.y -= speed*delta

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("damageble"):
		var bulletEffect := pBulletEffect.instantiate()
		bulletEffect.position = position
		get_parent().add_child(bulletEffect)
		
		var cam := get_tree().current_scene.find_child("Camera", true, false)
		cam.shake(0.8)
		
		area.damage(2)
		queue_free()
