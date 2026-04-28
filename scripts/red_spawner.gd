extends Node2D

var medium_enemy
var disabled = true
var was_active = false

func _init() -> void:
	Signals.area_entered.connect(check_area)
	Signals.area_exited.connect(check_area_dis)
	Signals.disable_everething.connect(disabling)
	Signals.inable_everething.connect(inabling)

func disabling():
	if not disabled:
		was_active = true
	disabled = true
	
func check_area_dis(body):
	if body == self:
		disabled = true
		was_active = false
	
func inabling():
	if was_active:
		disabled = false
		
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AnimationPlayer.play("idle")
	medium_enemy = preload("res://scenes/medium_enemy.tscn")
	
func check_area(body):
	if body == self:
		disabled = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	if not disabled:
		print("spawninf red")
		var newe = medium_enemy.instantiate()
		newe.position = position
		newe.disabled = false
		get_node("../../root").add_child(newe)
