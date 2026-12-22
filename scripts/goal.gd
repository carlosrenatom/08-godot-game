extends Area2D
## Portal de fim de fase: ao encostar, a fase é concluída.

signal reached


func _ready() -> void:
	add_to_group("goal")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		reached.emit()
