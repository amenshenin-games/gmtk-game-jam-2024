extends Camera2D

@export var player: Node2D
@export var no_move_zone = 100.0
@export var max_distance = 200.0
@export var speed = 800.0
@export var distance = 100.0

@export var zoom_small = 2
@export var zoom_big = 0.7
@export var zoom_speed = 10

@export var decay = 0.8  # How quickly the shaking stops [0, 1].
@export var max_offset = Vector2(75, 50)  # Maximum hor/ver shake in pixels.
@export var max_roll = 0.1  # Maximum rotation in radians (use sparingly).
@export var trauma_amount = 0.5
@export var max_trauma = 0.5

var trauma = 0.0  # Current shake strength.
var trauma_power = 2  # Trauma exponent. Use [2, 3].

var screen_size
var target_zoom
var rng

func _init() -> void:
	Signals.player_size_small.connect(small_zoom)
	Signals.player_size_medium.connect(medium_zoom)
	Signals.player_size_big.connect(big_zoom)
	rng = RandomNumberGenerator.new()
	Signals.player_take_damage.connect(add_trauma)

	
# Called when the node enters the scene tree for the first time.
func _ready():
	screen_size = get_viewport_rect().size
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	zoom = zoom.move_toward(Vector2(target_zoom, target_zoom), zoom_speed*delta)
	var direction = player.position - get_global_mouse_position()

	position = player.position - distance * direction / (screen_size / 2)
	
	if trauma:
		trauma = max(trauma - decay * delta, 0)
		shake()

func shake():
	var amount = pow(trauma, trauma_power)
	rotation = max_roll * amount * rng.randf_range(-1, 1)
	offset.x = max_offset.x * amount * rng.randf_range(-1, 1)
	offset.y = max_offset.y * amount * rng.randf_range(-1, 1)

func add_trauma(trauma_amount=self.trauma_amount):
	if trauma < max_trauma:
		trauma = min(trauma + trauma_amount, 1.0)

func small_zoom():
	target_zoom = zoom_small

func medium_zoom():
	target_zoom = 1
	
func big_zoom():
	target_zoom = zoom_big
