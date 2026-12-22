extends CharacterBody2D
## Inimigo: patrulha entre min_x e max_x, vira na parede e é
## derrotado quando o jogador pula em cima dele.

const GRAVITY := 1500.0

@export var min_x := 0.0
@export var max_x := 400.0
@export var speed := 70.0

var direction := -1.0
var body: Polygon2D


func _ready() -> void:
	add_to_group("enemies")
	body = $Body


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	velocity.x = direction * speed
	move_and_slide()
	if is_on_wall():
		direction *= -1.0
	if position.x <= min_x:
		position.x = min_x
		direction = 1.0
	elif position.x >= max_x:
		position.x = max_x
		direction = -1.0
	if body != null:
		body.scale.x = 1.0 if direction > 0.0 else -1.0


func stomp() -> void:
	GameState.add_stomp()
	queue_free()
