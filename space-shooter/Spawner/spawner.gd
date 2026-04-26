extends Node2D

const MIN_SPAWN_TIME : float = 1.5

var preLoadEnemies := [
	preload("res://Enemy/fast_enemy.tscn"),
	preload("res://Enemy/bouncer_slow_shooter.tscn"),
	preload("res://Enemy/slow_shooter.tscn")
]
var preLoadPowerUps := [
	preload("res://PowerUps/shield_power_up.tscn"),
	preload("res://PowerUps/rapid_fire_power_up.tscn"),
	preload("res://PowerUps/health_points_up.tscn")
]

var meteor := preload("res://Meteor/meteor.tscn")

@onready var spawnTimer := $spawnTimer
@onready var powerUpSpawnTimer := $PowerUpSpawnTimer

@export var nextSpawnTime := 5.0

@export var minPowerUpSpawnTime := 5.0
@export var maxPowerUpSpawnTime := 16.0

func _ready() -> void:
	randomize()
	spawnTimer.start(nextSpawnTime)
	powerUpSpawnTimer.start(minPowerUpSpawnTime)

#get random spwan position
func randomSpawnPosition() -> Vector2:
	var viewRect := get_viewport_rect()
	var xPos := randf_range(viewRect.position.x, viewRect.end.x)
	return Vector2(xPos,position.y)


func _on_spawn_timer_timeout() -> void:
	# Spawn an Enemy
#	add meteor to 0.2 chance
	if randf() < 0.2:
		var meteor := meteor.instantiate()
		meteor.position = randomSpawnPosition()
		get_tree().current_scene.add_child(meteor)

	var enemyPreload = preLoadEnemies[randi() % preLoadEnemies.size()]
	var enemy: Enemy = enemyPreload.instantiate()
	enemy.position = randomSpawnPosition()
	get_tree().current_scene.add_child(enemy)
	
#	Restart the timer
	nextSpawnTime -= 0.1
	if nextSpawnTime <= MIN_SPAWN_TIME:
		nextSpawnTime = MIN_SPAWN_TIME
	spawnTimer.start(nextSpawnTime)


func _on_power_up_spawn_timer_timeout() -> void:
	var _powerUpPreload = preLoadPowerUps[randi()% preLoadPowerUps.size()]
	var _powerUp : PowerUp = _powerUpPreload.instantiate()
	_powerUp.position = randomSpawnPosition()
	get_tree().current_scene.add_child(_powerUp)
	powerUpSpawnTimer.start(randf_range(minPowerUpSpawnTime, maxPowerUpSpawnTime))
