extends CharacterBody2D


@export var speed = 100.0
@export var attack_speed = 200.0
@export var acceleration = 1000
@export var damage = 20

@export var wait_time = 2
@export var health = 40



var player
var player_attack_area
var self_area
var shining = false

var state
var direction

var disabled = true
var was_active = false

func _init() -> void:
	Signals.player_attacked.connect(check_attack)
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
	state = "zone_out"
	_on_timer_timeout()
	if RandomNumberGenerator.new().randf() <= 0.3:
		shining = true
	else:
		$shine.visible = false
	
func take_damage_enemy(damage):
	if player.size_state == "big":
		damage *= 2
	if player.size_state == "mid":
		damage *= 1.5
	health -= damage
	velocity = Vector2(0, 0)
	if health <= 0:
		die()
	else:
		$AnimationPlayer.play("take_damage")
	
	state = "zone_out"

func die():
	if $AnimationPlayer.current_animation != "die":
		$sound_die.play()
		$Timer.stop()
		$CollisionShape2D.disabled = true
		$AnimationPlayer.play("die")
		if shining:
			var star = preload("res://scenes/star.tscn").instantiate()
			star.position = position
			star.size = "medium"
			star.set_scale(Vector2(4., 4.))
			get_parent().add_child(star)
	

func _physics_process(delta: float) -> void:
	if not disabled:
			
		velocity = velocity.move_toward(direction * speed, acceleration * delta)
		move_and_slide()
		
		if not $CollisionShape2D.disabled:
			for i in get_slide_collision_count():
				var collision = get_slide_collision(i)
				if "Player" == collision.get_collider().name:
					Signals.enemy_touched_player.emit(damage, position)

func check_attack():
	if player_attack_area.overlaps_body(self):
		take_damage_enemy(player.dmg)
			
		
func check_area(body):
	if body == self:
		disabled = false
	


func _on_timer_timeout() -> void:
	direction = (player.position - position).normalized()
	if not disabled:
		if state == "charging":
			state = "attacking"
			speed = 1000
		elif state == "attacking":
			state = "zone_out"
			speed = 0
			$AnimationPlayer.play("idle")
		elif state == "zone_out":
			state = "charging"
			$AnimationPlayer.play("attack")
	

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "die":
		queue_free()
