extends Area2D
## Moeda coletável: balança no lugar e some quando o jogador encosta.

signal collected

var base_y := 0.0
var time := 0.0


func _ready() -> void:
	add_to_group("coins")
	base_y = position.y
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	time += delta
	position.y = base_y + sin(time * 3.0) * 4.0


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		collected.emit()
		GameState.add_coin()
		queue_free()
