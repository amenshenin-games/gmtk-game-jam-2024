extends CharacterBody2D


@export var big_speed = 200.0
@export var medium_speed = 300.0
@export var small_speed = 400.0
@export var cknockback_speed = 1000.0
@export var acceleration = 5000.0
@export var attack_distance = 35

@export var invonrable_time = 1.
@export var immovable_time = 0.5
@export var attack_recharge_time = 0.3
@export var dmg = 50

var attack_animation_player
var attack
var health = 40
var size_state
var speed

var invonrable_timer
var immovable_timer 
var attack_recharge_timer
var bullet
var invornable = false 

var menue_active = true

func _ready() -> void:
	bullet = preload("res://scenes/player_bullet.tscn")
	attack_animation_player = get_node("AttackArea2D/AnimationPlayer")
	attack = get_node("AttackArea2D")
	Signals.enemy_touched_player.connect(take_damage)
	invonrable_timer = Timer.new()
	immovable_timer = Timer.new()
	attack_recharge_timer = Timer.new()
	add_child(invonrable_timer)
	add_child(immovable_timer)
	add_child(attack_recharge_timer)
	invonrable_timer.wait_time = invonrable_time
	immovable_timer.wait_time = immovable_time
	attack_recharge_timer.wait_time = attack_recharge_time
	invonrable_timer.one_shot = true
	immovable_timer.one_shot = true
	attack_recharge_timer.one_shot = true
	check_health(0)
	$AnimationPlayer.play("idle_"+size_state)
	Signals.disable_everething.emit()
	Signals.player_change_health.emit(health)
	#DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	
func take_damage(damage, direction):
	if invonrable_timer.is_stopped() and not $AnimationPlayer.current_animation == "death":
		invornable = true
		direction = (position - direction).normalized()
		velocity = direction * cknockback_speed
		invonrable_timer.start()
		animation_cancel("take_dmg_"+size_state)
		
		check_health(-damage)

		immovable_timer.start()
		Signals.player_take_damage.emit()
		#$CollisionShape2D.disabled = true
			
func restore_health(health):
	check_health(health)
	
func check_health(delta_health):
	health += delta_health 
	Signals.player_change_health.emit(health)
	if health < 0:
		$sound_die.play()
		$AnimationPlayer.play("death")
		Signals.disable_everething.emit()
		menue_active = true 
	elif health >= 120:
		if size_state != "big":
			set_size_big()
		elif delta_health > 0:
			$sound_heal.play()
		elif delta_health < 0:
			$sound_damage.play()
	elif health >= 60:
		if size_state != "mid":
			set_size_medium()
		elif delta_health > 0:
			$sound_heal.play()
		elif delta_health < 0:
			$sound_damage.play()
	else:
		if size_state != "small":
			set_size_small()
		elif delta_health > 0:
			$sound_heal.play()
		elif delta_health < 0:
			$sound_damage.play()

func set_size_small():
	if size_state == "mid":
		$sound_shrink.play()
		$AnimationPlayer.play("from_mid_to_small")
	size_state = "small"
	speed = small_speed
	#
	#self.scale = Vector2(0.5, 0.5)
	Signals.player_size_small.emit()

	
func set_size_medium():
	if size_state == "small":
		$sound_grow.play()
		$AnimationPlayer.play("from_small_to_mid")
	elif size_state == "big":
		$sound_shrink.play()
		$AnimationPlayer.play("from_big_to_mid")
	size_state = "mid"
	speed = medium_speed
	#self.scale = Vector2(1.8, 1.8)
	Signals.player_size_medium.emit()
	
func set_size_big():
	if size_state == "mid":
		$sound_grow.play()
		$AnimationPlayer.play("from_mid_to_big")
	size_state = "big"
	speed = big_speed
	#self.scale = Vector2(8, 8)
	Signals.player_size_big.emit()
	
func animation_cancel(animation):
	if $AnimationPlayer.current_animation == "from_small_to_mid":
		scale = Vector2(1.8, 1.8)
		$AttackArea2D.scale = Vector2(2, 2)
		attack_distance = 25
	elif $AnimationPlayer.current_animation == "from_mid_to_small":
		scale = Vector2(0.5, 0.5)
		$AttackArea2D.scale = Vector2(4, 4)
		attack_distance = 35
	elif $AnimationPlayer.current_animation == "from_mid_to_big":
		scale = Vector2(8, 8)
		$AttackArea2D.scale = Vector2(1, 1)
		attack_distance = 20
	elif $AnimationPlayer.current_animation == "from_big_to_mid":
		scale = Vector2(1.8, 1.8)
		attack_distance = 25
		$AttackArea2D.scale = Vector2(2, 2)
	else:
		$AnimationPlayer.play(animation)
		
func toggle_menue():
	if not menue_active: 
		Signals.disable_everething.emit()
		menue_active = true
		$CanvasLayer.visible = true
	else:
		Signals.inable_everething.emit()
		menue_active = false
		$CanvasLayer.visible = false
	
func _process(delta: float) -> void:
	$Area2D.scale = Vector2(1/scale.x, 1/scale.y)
	if Input.is_action_just_pressed("pause"):
		toggle_menue()
	if not menue_active: 
		if invornable and invonrable_timer.is_stopped():
			invornable = false
			$AnimationPlayer.play("idle_"+size_state)
			
		var mouse_pos = get_global_mouse_position()
		var direction = (mouse_pos - position).normalized()
		attack.position = attack_distance*direction
		if direction.y < 0:
			attack.rotation = -acos( direction.x  / (sqrt(pow(direction.x, 2)+ pow(direction.y, 2))))
		else:
			attack.rotation = acos( direction.x  / (sqrt(pow(direction.x, 2)+ pow(direction.y, 2))))
		if attack_recharge_timer.is_stopped():
			if Input.is_action_pressed("attack"):
				Signals.player_attacked.emit()
				attack_animation_player.stop()
				attack_animation_player.play("attack")
				animation_cancel("attack_"+size_state)
				attack_recharge_timer.start()
				$sound_attack.play()
			if Input.is_action_just_pressed("shoot"):
				animation_cancel("attack_"+size_state)
				var newb = bullet.instantiate()
				get_tree().get_root().add_child(newb)
				newb.global_position =  $AttackArea2D.get_node("Arrow").global_position
				newb.scale = scale
				if size_state == "mid":
					newb.scale *= 1.5
				elif size_state == "small":
					newb.scale *= 3
				newb.direction = direction
				attack_recharge_timer.start()
				$sound_shoot.play()

func _physics_process(delta):
	if not menue_active:
		var direction = Vector2(
				int(Input.is_action_pressed("move_right")) - int(Input.is_action_pressed("move_left")), 
				int(Input.is_action_pressed("move_back")) - int(Input.is_action_pressed("move_forward"))
				)
		direction = direction.normalized()
		if immovable_timer.is_stopped():
			velocity = velocity.move_toward(direction * speed, acceleration * delta)
		else:
			velocity = velocity.move_toward(Vector2(0, 0), acceleration * delta)
			
		
		move_and_slide()


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "death":
		get_tree().reload_current_scene()
	$AnimationPlayer.play("idle_"+size_state)


func _on_area_2d_body_entered(body: Node2D) -> void:
	Signals.area_entered.emit(body)


func _on_area_2d_area_entered(area: Area2D) -> void:
	Signals.area_entered.emit(area)


func _on_play_button_up() -> void:
	toggle_menue()


func _on_exit_button_up() -> void:
	get_tree().quit()


func _on_restart_button_up() -> void:
	get_tree().reload_current_scene()


func _on_area_2d_area_exited(area: Area2D) -> void:
	Signals.area_exited.emit(area)


func _on_music_toggled(toggled_on: bool) -> void:
	if toggled_on:
		$music.play()
	else:
		$music.stop()
