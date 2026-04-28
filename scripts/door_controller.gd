extends StaticBody2D

var player_attack_area
var player
var curr_dmg = 0
var dmg_to_anim = {0: "full", 1: "hit_1", 2: "hit_2", 3: "destroy"}
func _ready() -> void:
	player = get_node("../Player")
	player_attack_area = get_node("../Player/AttackArea2D")
	Signals.player_attacked.connect(check_attack)
	$AnimationPlayer.play("full")
	pass # Replace with function body.

func check_attack():
	if player.size_state == "big" and player_attack_area.overlaps_body(self):
		curr_dmg += 1
		$AnimationPlayer.play(dmg_to_anim[curr_dmg])
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
