extends CharacterBody2D


@export var speed = 400
@export var acceleration = 300
@export var damage = 20
@export var max_speed = 400
@export var health = 10

var player
var player_attack_area
var self_area
var shining = false
var disabled = true
var was_active = false

func _init() -> void:
	Signals.area_entered.connect(check_area)
	Signals.disable_everething.connect(disabling)
	Signals.inable_everething.connect(inabling)

func disabling():
	if not disabled:
		was_active = true
	disabled = true
	
func inabling():
	if was_active:
		disabled = false
	
func _ready() -> void:
	player = get_node("../Player")
	player_attack_area = get_node("../Player/AttackArea2D")
	self_area = get_node("CollisionShape2D")
	$AnimationPlayer.play("idle")
	if RandomNumberGenerator.new().randf() <= 0.3:
		shining = true
	else:
		$shine.visible = false

	
func take_damage_enemy(damage):
	health -= damage
	velocity = Vector2(0, 0)
	if health <= 0:
		die()
	else:
		$AnimationPlayer.play("take_damage")
	
func die():
	if $AnimationPlayer.current_animation != "die":
		$sound_die.play()
		disabled = true
		$CollisionShape2D.disabled = true
		$AnimationPlayer.play("die")
		if shining:
			var star = preload("res://scenes/star.tscn").instantiate()
			star.position = position
			star.size = "small"
			get_parent().add_child(star)
	
func _process(delta: float) -> void:
	if not disabled:
		if Input.is_action_pressed("attack"):
			if player_attack_area.overlaps_body(self):
				take_damage_enemy(100)

func _physics_process(delta: float) -> void:
	if not disabled:
		var direction = (player.position - position).normalized()
		
		velocity = velocity.move_toward((player.position - position)*speed, acceleration * delta)
		velocity = velocity.move_toward(direction*speed, acceleration * delta)
		if velocity.length() > max_speed:
			velocity = velocity.normalized() * max_speed 
		move_and_slide()
		for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			if "Player" == collision.get_collider().name:
				if player.size_state == "big":
					take_damage_enemy(health)
				else:
					Signals.enemy_touched_player.emit(damage, position)
			
			
func check_area(body):
	if body == self:
		disabled = false

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "die":
		queue_free()
