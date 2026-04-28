extends Node2D

var size
@export var health_restore = 20
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AnimationPlayer.play("idle")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("restore_health"):
		print("star rstrhlth")
		if size == "medium":
			health_restore *= 3
		print("restoring ", health_restore)
		body.restore_health(health_restore)
		queue_free()
