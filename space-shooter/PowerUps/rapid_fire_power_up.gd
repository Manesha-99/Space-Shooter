extends PowerUp

@export var rapidFireTime : float = 4 

func applyPowerUp(player:Player):
	player.applyRapidFire(rapidFireTime)
