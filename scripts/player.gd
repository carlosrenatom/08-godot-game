extends CharacterBody2D
## Jogador: andar, pular, gravidade, dano com invencibilidade e stomp.

signal hurt
signal fell

const SPEED := 280.0
const JUMP_VELOCITY := -560.0
const GRAVITY := 1500.0
const COYOTE_TIME := 0.12
const INVULNERABLE_TIME := 1.0

var coyote_timer := 0.0
var invulnerable_timer := 0.0
var body: Polygon2D


func _ready() -> void:
	add_to_group("player")
	body = $Body


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		coyote_timer = COYOTE_TIME
	coyote_timer = maxf(0.0, coyote_timer - delta)
	invulnerable_timer = maxf(0.0, invulnerable_timer - delta)

	var direction := 0.0
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		direction -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		direction += 1.0
	if direction == 0.0:
		direction = Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * SPEED

	var wants_jump := Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
	if wants_jump and (is_on_floor() or coyote_timer > 0.0):
		velocity.y = JUMP_VELOCITY
		coyote_timer = 0.0

	move_and_slide()
	_handle_collisions()

	# Efeito visual da invencibilidade.
	if body != null:
		body.modulate.a = 0.4 if invulnerable_timer > 0.0 and int(Time.get_ticks_msec() / 120) % 2 == 0 else 1.0

	# Orientação do corpo conforme a direção.
	if body != null and direction != 0.0:
		body.scale.x = 1.0 if direction > 0.0 else -1.0


func _handle_collisions() -> void:
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider == null or not collider.is_in_group("enemies"):
			continue
		# Pulo em cima do inimigo: a normal da colisão aponta para cima.
		if velocity.y > 0.0 and collision.get_normal().y < -0.5:
			velocity.y = JUMP_VELOCITY * 0.6
			collider.stomp()
			return
		elif invulnerable_timer <= 0.0:
			invulnerable_timer = INVULNERABLE_TIME
			hurt.emit()


func respawn(spawn_position: Vector2) -> void:
	position = spawn_position
	velocity = Vector2.ZERO
	invulnerable_timer = INVULNERABLE_TIME
