extends Node2D


# Called when the node enters the scene tree for the first time.
func _init() -> void:
	Signals.player_change_health.connect(show_health)

func show_health(health):
	print(health)
	if health >= 20:
		$"20".visible = true
	else:
		$"20".visible = false
	if health >= 40:
		$"40".visible = true
	else:
		$"40".visible = false
	if health >= 60:
		$"60".visible = true
	else:
		$"60".visible = false
	if health >= 80:
		$"80".visible = true
	else:
		$"80".visible = false
	if health >= 100:
		$"100".visible = true
	else:
		$"100".visible = false
	if health >= 120:
		$"120".visible = true
	else:
		$"120".visible = false
			
	 
