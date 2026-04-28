extends Node

signal enemy_touched_player(damage, drection)
signal player_size_small()
signal player_size_medium()
signal player_size_big()
signal player_take_damage()
signal player_attacked()
signal area_entered(body)
signal area_exited(body)
signal disable_everething()
signal inable_everething()

signal player_enterd_area(area)

signal player_change_health(health)

func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
