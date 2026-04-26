extends Area2D
class_name Player

var plBullet := preload("res://Bullet/bullet.tscn")

@onready var animatedSprite := $AnimatedSprite2D
@onready var firingPosition := $FiringPositions
@onready var fireDelayTimer := $FireDelayTimer
@onready var invincibilityTimer := $InvincibilityTimer
@onready var shieldSprite := $Shield
@onready var rapidFireTimer := $RapidFireTimer

@export var speed: float = 100
var life: int = 3
@export var damageInvincibilityTime := 2.0
var superSpeed: float = 300
var vel :=  Vector2.ZERO

@export var normalFireDelay: float = 0.25
@export var rapidFireDelay: float = 0.12
var fireDelay: float = normalFireDelay

var touchActive := false
var touchIndex := -1
var touchDelta := Vector2.ZERO

func _ready() -> void:
	shieldSprite.visible = false
	print("lives before signal", life)
	Signals.emit_signal("on_player_life_changed", life)
	await get_tree().process_frame
	print("lives after signal", life)

#animating the player
func _process(_delta: float) -> void:
	if vel.x < 0:
		animatedSprite.play("Left")
	elif vel.x > 0:
		animatedSprite.play("Right")
	else:
		animatedSprite.play("Straight")

#	shooting process (auto-fire while a finger is on screen)
	if (Input.is_action_pressed("shoot") or touchActive) and fireDelayTimer.is_stopped():
		fireDelayTimer.start(fireDelay)
		for child in firingPosition.get_children():
			var bullet := plBullet.instantiate()
			bullet.global_position = child.global_position
			get_tree().current_scene.add_child(bullet)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		print("touch ", event.index, " pressed=", event.pressed)
		if event.pressed and not touchActive:
			touchActive = true
			touchIndex = event.index
		elif not event.pressed and event.index == touchIndex:
			touchActive = false
			touchIndex = -1
	elif event is InputEventScreenDrag and event.index == touchIndex:
		touchDelta += event.relative
		
func _physics_process(delta:float) -> void:
	var dirVec := Vector2.ZERO

	if Input.is_action_pressed("move_left"):
		dirVec.x -= 1
	if Input.is_action_pressed("move_right"):
		dirVec.x += 1
	if Input.is_action_pressed("move_up"):
		dirVec.y -= 1
	if Input.is_action_pressed("move_down"):
		dirVec.y += 1

	if dirVec != Vector2.ZERO:
		if Input.is_action_pressed("move_fast"):
			dirVec = dirVec.normalized() * superSpeed
		else:
			dirVec = dirVec.normalized() * speed
	vel = dirVec
	position += vel * delta

	# apply touch drag (1:1 with finger movement, then consumed)
	if touchDelta != Vector2.ZERO:
		position += touchDelta
		# expose drag direction to the animator so the ship banks while dragging
		vel.x = touchDelta.x / delta
		touchDelta = Vector2.ZERO

	#keep player within the playing area
	var viewRect := get_viewport_rect()
	position.x = clamp(position.x,0,viewRect.size.x)
	position.y = clamp(position.y,0,viewRect.size.y)
	
func damage(amount: int):
	if !invincibilityTimer.is_stopped():
		return
	applyShield(damageInvincibilityTime)
	life -= amount
	Signals.emit_signal("on_player_life_changed",life)
	
	var cam := get_tree().current_scene.find_child("Camera", true, false)
	cam.shake(6)
	
	if life <= 0:
		print("Player died!")
		Signals.emit_signal("on_player_died")
		queue_free()

func applyShield(time:float):
	invincibilityTimer.start(time+invincibilityTimer.time_left)
	shieldSprite.visible = true

func applyRapidFire(time:float):
	fireDelay = rapidFireDelay
	rapidFireTimer.start(time + rapidFireTimer.time_left)

func applyHP(amount:int):
	if life >= 3:
		return
	life += amount
	Signals.emit_signal("on_player_life_changed",life)

func _on_invincibility_timer_timeout() -> void:
	shieldSprite.visible = false

func _on_rapid_fire_timer_timeout() -> void:
	fireDelay = normalFireDelay
