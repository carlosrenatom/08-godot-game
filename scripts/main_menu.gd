extends Control
## Menu principal: jogar, ver como jogar e ver o recorde.


func _ready() -> void:
	var high_label := $Center/VBox/HighScoreLabel as Label
	high_label.text = "Recorde: %d pontos" % GameState.high_score


func _on_play_pressed() -> void:
	GameState.reset_run()
	get_tree().change_scene_to_file("res://scenes/level.tscn")


func _on_how_pressed() -> void:
	var panel := $Center/VBox/HowPanel as PanelContainer
	panel.visible = not panel.visible


func _on_menu_quit_pressed() -> void:
	get_tree().quit()
