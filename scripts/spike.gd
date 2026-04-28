extends StaticBody2D



func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.get_name() == "Player":
			Signals.enemy_touched_player.emit(50, position)
