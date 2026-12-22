extends Node2D
## Fase genérica: monta plataformas, moedas, inimigos, jogador e
## portal a partir de LevelData, e gerencia HUD, pausa, vitória e derrota.

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const COIN_SCENE := preload("res://scenes/coin.tscn")
const GOAL_SCENE := preload("res://scenes/goal.tscn")

const FALL_Y := 760.0

var level_data: Dictionary = {}
var player: CharacterBody2D
var camera: Camera2D
var world: Node2D
var hud: CanvasLayer
var score_label: Label
var lives_label: Label
var level_label: Label
var coins_label: Label
var time_label: Label
var high_label: Label
var pause_panel: PanelContainer
var win_panel: PanelContainer
var win_title: Label
var win_detail: Label
var lose_panel: PanelContainer
var lose_detail: Label
var total_coins := 0
var elapsed := 0.0
var game_paused := false
var level_finished := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	level_data = LevelData.get_level(GameState.current_level)
	GameState.level_start_score = GameState.score
	_build_world()
	_build_hud()
	_update_hud()


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel") and not level_finished:
		_toggle_pause()
	if game_paused or level_finished:
		return
	elapsed += delta
	_update_time_label()
	if player != null and camera != null:
		camera.position = player.position
	if player != null and player.position.y > FALL_Y:
		_on_player_fell()


func _build_world() -> void:
	world = Node2D.new()
	world.name = "World"
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)

	# Chão e plataformas.
	for rect in level_data["platforms"]:
		_add_platform(rect)

	# Moedas.
	for pos in level_data["coins"]:
		var coin := COIN_SCENE.instantiate()
		coin.position = pos
		coin.collected.connect(_on_coin_collected)
		world.add_child(coin)
	total_coins = level_data["coins"].size()

	# Inimigos.
	for enemy_data in level_data["enemies"]:
		var enemy := ENEMY_SCENE.instantiate()
		enemy.position = enemy_data["pos"]
		enemy.min_x = enemy_data["min_x"]
		enemy.max_x = enemy_data["max_x"]
		enemy.speed = enemy_data["speed"]
		world.add_child(enemy)

	# Portal.
	var goal := GOAL_SCENE.instantiate()
	goal.position = level_data["goal"]
	goal.reached.connect(_on_goal_reached)
	world.add_child(goal)

	# Jogador.
	player = PLAYER_SCENE.instantiate()
	player.position = level_data["spawn"]
	player.hurt.connect(_on_player_hurt)
	world.add_child(player)

	# Câmera.
	camera = Camera2D.new()
	camera.position = player.position
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(level_data["width"])
	camera.limit_bottom = 540
	world.add_child(camera)
	camera.make_current()


func _add_platform(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	var shape := CollisionShape2D.new()
	var rect_shape := RectangleShape2D.new()
	rect_shape.size = rect.size
	shape.shape = rect_shape
	body.add_child(shape)
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-rect.size.x / 2, -rect.size.y / 2),
		Vector2(rect.size.x / 2, -rect.size.y / 2),
		Vector2(rect.size.x / 2, rect.size.y / 2),
		Vector2(-rect.size.x / 2, rect.size.y / 2),
	])
	visual.color = Color(0.55, 0.37, 0.24)
	body.add_child(visual)
	var top := Polygon2D.new()
	top.polygon = PackedVector2Array([
		Vector2(-rect.size.x / 2, -rect.size.y / 2),
		Vector2(rect.size.x / 2, -rect.size.y / 2),
		Vector2(rect.size.x / 2, -rect.size.y / 2 + 8),
		Vector2(-rect.size.x / 2, -rect.size.y / 2 + 8),
	])
	top.color = Color(0.25, 0.62, 0.30)
	body.add_child(top)
	world.add_child(body)


func _build_hud() -> void:
	hud = CanvasLayer.new()
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(hud)

	var bg := ColorRect.new()
	bg.color = Color(0.49, 0.78, 0.89)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(bg)
	# O fundo fica atrás de tudo: mova-o para o início da lista.
	hud.move_child(bg, 0)

	var top_bar := ColorRect.new()
	top_bar.color = Color(0.1, 0.12, 0.18, 0.75)
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.custom_minimum_size = Vector2(0, 40)
	top_bar.offset_bottom = 40
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(top_bar)

	level_label = _make_label("Fase 1", 20, Vector2(12, 8))
	hud.add_child(level_label)
	score_label = _make_label("Pontos: 0", 20, Vector2(300, 8))
	hud.add_child(score_label)
	coins_label = _make_label("Moedas: 0/0", 20, Vector2(480, 8))
	hud.add_child(coins_label)
	lives_label = _make_label("Vidas: 3", 20, Vector2(640, 8))
	hud.add_child(lives_label)
	time_label = _make_label("Tempo: 00:00", 20, Vector2(760, 8))
	hud.add_child(time_label)
	high_label = _make_label("Recorde: 0", 16, Vector2(12, 516))
	hud.add_child(high_label)
	var help_label := _make_label("Setas ou A/D: mover   Espaço: pular   Esc: pausa", 14, Vector2(560, 516))
	hud.add_child(help_label)

	pause_panel = _make_panel("Pausado", ["Continuar", "Reiniciar fase", "Menu"])
	pause_panel.visible = false
	hud.add_child(pause_panel)
	win_panel = _make_panel("Fase concluída!", ["Próxima fase", "Jogar novamente", "Menu"])
	win_panel.visible = false
	hud.add_child(win_panel)
	lose_panel = _make_panel("Fim de jogo", ["Tentar de novo", "Menu"])
	lose_panel.visible = false
	hud.add_child(lose_panel)

	win_title = win_panel.get_node("VBox/Title") as Label
	win_detail = win_panel.get_node("VBox/Detail") as Label
	lose_detail = lose_panel.get_node("VBox/Detail") as Label


func _make_label(text: String, font_size: int, pos: Vector2) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	return label


func _make_panel(title: String, buttons: Array) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(380, 0)
	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	var title_label := Label.new()
	title_label.name = "Title"
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 30)
	vbox.add_child(title_label)
	var detail := Label.new()
	detail.name = "Detail"
	detail.text = ""
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.add_theme_font_size_override("font_size", 18)
	vbox.add_child(detail)
	for button_text in buttons:
		var button := Button.new()
		button.text = button_text
		button.custom_minimum_size = Vector2(300, 44)
		button.pressed.connect(_on_panel_button.bind(button_text))
		vbox.add_child(button)
	return panel


func _on_panel_button(button_text: String) -> void:
	match button_text:
		"Continuar":
			_toggle_pause()
		"Reiniciar fase", "Tentar de novo", "Jogar novamente":
			_restart_level()
		"Próxima fase":
			_next_level()
		"Menu":
			_go_to_menu()


func _toggle_pause() -> void:
	if level_finished:
		return
	game_paused = not game_paused
	get_tree().paused = game_paused
	pause_panel.visible = game_paused


func _restart_level() -> void:
	get_tree().paused = false
	GameState.score = GameState.level_start_score
	GameState.coins = 0
	GameState.stomps = 0
	GameState.lives = GameLogic.MAX_LIVES
	get_tree().change_scene_to_file("res://scenes/level.tscn")


func _next_level() -> void:
	get_tree().paused = false
	if GameLogic.has_next_level(GameState.current_level):
		GameState.current_level = GameLogic.next_level(GameState.current_level)
		GameState.coins = 0
		get_tree().change_scene_to_file("res://scenes/level.tscn")
	else:
		_go_to_menu()


func _go_to_menu() -> void:
	get_tree().paused = false
	GameState.reset_run()
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_coin_collected() -> void:
	_update_hud()


func _on_player_hurt() -> void:
	if level_finished:
		return
	var over := GameState.lose_life()
	_update_hud()
	if over:
		_show_lose()
	else:
		player.respawn(level_data["spawn"])


func _on_player_fell() -> void:
	# Cair no vazio conta como dano e volta ao início da fase.
	if level_finished:
		return
	var over := GameState.lose_life()
	_update_hud()
	if over:
		_show_lose()
	else:
		player.respawn(level_data["spawn"])


func _on_goal_reached() -> void:
	if level_finished:
		return
	level_finished = true
	var time_left := maxf(0.0, float(level_data["par_time"]) - elapsed)
	var bonus := GameState.complete_level(time_left)
	win_detail.text = "Pontos: %d  |  Bônus: +%d  |  Moedas: %d/%d" % [GameState.score, bonus, GameState.coins, total_coins]
	if not GameLogic.has_next_level(GameState.current_level):
		win_title.text = "Você venceu o jogo!"
		win_detail.text += "\nRecorde: %d" % GameState.high_score
		# Sem próxima fase: esconde o botão correspondente.
		for child in win_panel.get_node("VBox").get_children():
			if child is Button and child.text == "Próxima fase":
				child.visible = false
	get_tree().paused = true
	win_panel.visible = true
	_update_hud()


func _show_lose() -> void:
	level_finished = true
	lose_detail.text = "Pontos: %d  |  Recorde: %d" % [GameState.score, GameState.high_score]
	get_tree().paused = true
	lose_panel.visible = true


func _update_hud() -> void:
	if level_label != null:
		level_label.text = "Fase %d — %s" % [GameState.current_level, level_data["name"]]
	if score_label != null:
		score_label.text = "Pontos: %d" % GameState.score
	if coins_label != null:
		coins_label.text = "Moedas: %d/%d" % [GameState.coins, total_coins]
	if lives_label != null:
		lives_label.text = "Vidas: %d" % GameState.lives
	if high_label != null:
		high_label.text = "Recorde: %d" % GameState.high_score
	_update_time_label()


func _update_time_label() -> void:
	if time_label != null:
		time_label.text = "Tempo: %s" % GameLogic.format_time(elapsed)
