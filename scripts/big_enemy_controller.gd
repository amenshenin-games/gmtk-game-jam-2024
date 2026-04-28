extends CharacterBody2D


@export var speed = 100.0
@export var acceleration = 1000
@export var damage = 50
@export var camera: Node2D
@export var camera_shake = 0.
var player
var player_attack_area
var self_area
var to_shake = false
var sleep = true
var disabled = true
var was_active = false

func _init() -> void:
	Signals.player_size_small.connect(_on_player_small)
	Signals.player_size_medium.connect(_on_player_mid)
	Signals.disable_everething.connect(disabling)
	Signals.inable_everething.connect(inabling)
	Signals.area_exited.connect(check_area_dis)
	Signals.area_entered.connect(check_area)

func disabling():
	if not sleep:
		was_active = true
	sleep = true
	
func inabling():
	if was_active:
		disabled = false
		
func check_area_dis(body):
	if body == self:
		disabled = true
		
func check_area(body):
	if body == self:
		disabled = false
		sleep = false
		
func _ready() -> void:
	$AnimationPlayer.play("jump")
	player = get_node("../Player")
	player_attack_area = get_node("../Player/AttackArea2D")
	self_area = get_node("CollisionShape2D")
	sleep = true
	
func take_damage_enemy(damage):
	pass
	
func _process(delta: float) -> void:
	pass
func _physics_process(delta: float) -> void:
	if not sleep and not disabled:
		if camera_shake > 0:
			if to_shake:
				pass #camera.add_trauma(camera_shake)
			to_shake = !to_shake
		if Input.is_action_pressed("attack"):
			if player_attack_area.overlaps_body(self):
				if player.size_state == "big":
					var direction = (position - player.position).normalized()
					velocity = direction * 400
		var direction = (player.position - position).normalized()
		
		velocity = velocity.move_toward(direction * speed, acceleration * delta)
		move_and_slide()
		for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			if "Player" == collision.get_collider().name:
				Signals.enemy_touched_player.emit(damage, position)

func _on_player_small():
	$AnimationPlayer.play("sleep")
	sleep = true

func _on_player_mid():
	$AnimationPlayer.play("jump")
	sleep = false
