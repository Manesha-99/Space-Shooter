extends PowerUp

var healthUpAmount : int = 1 

func applyPowerUp(player:Player):
	player.applyHP(healthUpAmount)
