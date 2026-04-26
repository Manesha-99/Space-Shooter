extends PowerUp

@export var shieldTime :float= 4

func applyPowerUp(player: Player) -> void:
	player.applyShield(shieldTime)
