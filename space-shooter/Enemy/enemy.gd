extends Area2D
class_name Enemy

var plBullet := preload("res://Bullet/enemy_bullet.tscn")
var  plEnemyExplosion := preload("res://Enemy/enemy_explosion.tscn")

@export var verticalSpeed := 40
@export var health: int = 20

@onready var firingPositions := $FiringPositions

var playerInArea: Player = null

#func _process(delta):
	#if playerInArea != null:
		#print("Dealing Damage to player")
		#playerInArea.damage(1)
#		it does not properly override the process func from both fastEnemy and Enemy 

func _physics_process(delta: float) -> void:
	position.y += verticalSpeed*delta
	
	if playerInArea != null:
		#print("dealing damage to player!")
		playerInArea.damage(1)

func fire():
	for child in firingPositions.get_children():
		var bullet := plBullet.instantiate()
		bullet.global_position = child.global_position
		get_tree().current_scene.add_child(bullet)

func damage(amount: int):
	if health <= 0:
		return
	health -= amount
	if health <= 0:
		var effect := plEnemyExplosion.instantiate()
		effect.global_position = global_position
		get_tree().current_scene.add_child(effect)
		
		Signals.emit_signal("on_score_increment",1)
		
		queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area is Player:
		print("Player Detected!")
		playerInArea = area

func _on_area_exited(area: Area2D) -> void:
	if area is Player:
		playerInArea = null
