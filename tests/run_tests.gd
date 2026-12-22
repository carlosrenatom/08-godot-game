extends SceneTree
## Testes de lógica e de cenas, rodados sem interface gráfica:
##   godot --headless -s tests/run_tests.gd
## Não depende do autoload GameState (que não existe neste modo).

var passed := 0
var failed := 0
var _ran := false


func check(condition: bool, name: String) -> void:
	if condition:
		passed += 1
		print("PASS: ", name)
	else:
		failed += 1
		print("FAIL: ", name)


func _process(_delta: float) -> bool:
	if _ran:
		return false
	_ran = true
	_run_all()
	print("----")
	print("Resultado: %d passaram, %d falharam" % [passed, failed])
	quit(0 if failed == 0 else 1)
	return true


func _run_all() -> void:
	var GL = load("res://scripts/game_logic.gd")
	var LD = load("res://scripts/level_data.gd")

	# --- Regras puras (GameLogic) ---
	check(GL.coin_score(3) == 300, "coin_score(3) == 300")
	check(GL.coin_score(0) == 0, "coin_score(0) == 0")
	check(GL.coin_score(-2) == 0, "coin_score negativo vira 0")
	check(GL.stomp_score(2) == 400, "stomp_score(2) == 400")
	check(GL.apply_damage(3) == 2, "apply_damage(3) == 2")
	check(GL.apply_damage(1) == 0, "apply_damage(1) == 0")
	check(GL.apply_damage(0) == 0, "apply_damage(0) fica em 0")
	check(GL.is_game_over(0), "is_game_over(0) == true")
	check(not GL.is_game_over(1), "is_game_over(1) == false")
	check(GL.level_bonus(60.0) == 500, "level_bonus(60) == 500")
	check(GL.level_bonus(0.0) == 0, "level_bonus(0) == 0")
	check(GL.level_bonus(30.0) == 250, "level_bonus(30) == 250")
	check(GL.total_score(2, 1, 50) == 450, "total_score(2, 1, 50) == 450")
	check(GL.next_level(1) == 2, "next_level(1) == 2")
	check(GL.next_level(3) == -1, "next_level(3) == -1 (não há próxima)")
	check(GL.has_next_level(2), "has_next_level(2) == true")
	check(not GL.has_next_level(3), "has_next_level(3) == false")
	check(GL.format_time(90.0) == "01:30", "format_time(90) == 01:30")
	check(GL.format_time(5.0) == "00:05", "format_time(5) == 00:05")
	check(GL.clamp_lives(5) == 3, "clamp_lives(5) == 3")
	check(GL.TOTAL_LEVELS == 3, "TOTAL_LEVELS == 3")

	# --- Dados das fases (LevelData) ---
	check(LD.level_count() == 3, "level_count() == 3")
	for i in range(1, 4):
		var data: Dictionary = LD.get_level(i)
		check(data["name"] != "", "fase %d tem nome" % i)
		check(float(data["width"]) > 0.0, "fase %d tem largura" % i)
		check((data["platforms"] as Array).size() >= 4, "fase %d tem plataformas" % i)
		check((data["coins"] as Array).size() >= 6, "fase %d tem moedas" % i)
		check((data["enemies"] as Array).size() >= 2, "fase %d tem inimigos" % i)
		check((data["goal"] as Vector2).x < float(data["width"]), "fase %d: portal dentro da fase" % i)
		check((data["spawn"] as Vector2).x > 0.0, "fase %d: spawn válido" % i)
		# Vão máximo entre trechos de chão (y == 500): o pulo alcança ~210 px.
		var ground_gaps := _max_ground_gap(data["platforms"])
		check(ground_gaps <= 200.0, "fase %d: maior vão de chão %.0f <= 200" % [i, ground_gaps])
		for enemy_data in data["enemies"]:
			check(float(enemy_data["min_x"]) < float(enemy_data["max_x"]), "fase %d: patrulha do inimigo válida" % i)
			check(float(enemy_data["speed"]) > 0.0, "fase %d: inimigo tem velocidade" % i)

	# --- Cenas carregam e instanciam ---
	var scene_paths := [
		"res://scenes/main.tscn", "res://scenes/level.tscn",
		"res://scenes/player.tscn", "res://scenes/enemy.tscn",
		"res://scenes/coin.tscn", "res://scenes/goal.tscn",
	]
	for path in scene_paths:
		var packed: PackedScene = load(path)
		check(packed != null, "cena carrega: %s" % path)

	var player = load("res://scenes/player.tscn").instantiate()
	root.add_child(player)
	check(player.is_in_group("player"), "jogador está no grupo 'player'")
	check(player.has_method("respawn"), "jogador tem respawn()")
	player.free()

	var enemy = load("res://scenes/enemy.tscn").instantiate()
	root.add_child(enemy)
	check(enemy.is_in_group("enemies"), "inimigo está no grupo 'enemies'")
	check(enemy.has_method("stomp"), "inimigo tem stomp()")
	enemy.min_x = 0.0
	enemy.max_x = 200.0
	enemy.speed = 80.0
	check(enemy.max_x > enemy.min_x, "inimigo aceita patrulha configurada")
	enemy.free()

	var coin = load("res://scenes/coin.tscn").instantiate()
	root.add_child(coin)
	check(coin.is_in_group("coins"), "moeda está no grupo 'coins'")
	check(coin.has_signal("collected"), "moeda tem sinal collected")
	coin.free()

	var goal = load("res://scenes/goal.tscn").instantiate()
	root.add_child(goal)
	check(goal.is_in_group("goal"), "portal está no grupo 'goal'")
	check(goal.has_signal("reached"), "portal tem sinal reached")
	goal.free()


func _max_ground_gap(platforms: Array) -> float:
	# Maior distância horizontal entre trechos de chão (plataformas em y == 500).
	var segments: Array = []
	for rect in platforms:
		var r := rect as Rect2
		if absf(r.position.y - 500.0) < 0.1:
			segments.append(r)
	segments.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.position.x < b.position.x)
	var worst := 0.0
	for i in range(segments.size() - 1):
		var gap: float = segments[i + 1].position.x - (segments[i].position.x + segments[i].size.x)
		worst = maxf(worst, gap)
	return worst
