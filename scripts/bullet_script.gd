extends Area2D

@export var speed = 400
@export var exsist_time = 1.1
@export var damage = 10
var direction
var flag = false
var existance_timer
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AnimationPlayer.play("yes")
	body_entered.connect(_on_body_enter)
	existance_timer = Timer.new()
	add_child(existance_timer)
	existance_timer.wait_time = exsist_time
	existance_timer.start()
	existance_timer.one_shot = true
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not flag:
		if direction.y < 0:
			rotation = -acos( direction.x  / (sqrt(pow(direction.x, 2)+ pow(direction.y, 2))))
		else:
			rotation = acos( direction.x  / (sqrt(pow(direction.x, 2)+ pow(direction.y, 2))))
		flag = true
	position = position.move_toward(position + speed *direction, speed * delta)
	if existance_timer.is_stopped():
		queue_free()

func _on_body_enter(body):
	if body.has_method("take_damage_enemy"):
		body.take_damage_enemy(damage)
		queue_free()
		
