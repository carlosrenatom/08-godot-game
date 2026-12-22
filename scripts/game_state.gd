extends Node
## Autoload: estado da partida, compartilhado entre menu e fases.
## O recorde é salvo em user://save.cfg (fora do repositório).

const SAVE_PATH := "user://save.cfg"

var current_level: int = 1
var score: int = 0
var coins: int = 0
var stomps: int = 0
var lives: int = GameLogic.MAX_LIVES
var high_score: int = 0
var level_start_score: int = 0


func _ready() -> void:
	load_high_score()


func reset_run() -> void:
	current_level = 1
	score = 0
	coins = 0
	stomps = 0
	lives = GameLogic.MAX_LIVES


func reset_level_state() -> void:
	# Mantém o placar da partida, mas reinicia moedas da fase.
	coins = 0


func add_coin() -> void:
	coins += 1
	score += GameLogic.COIN_VALUE


func add_stomp() -> void:
	stomps += 1
	score += GameLogic.STOMP_VALUE


func add_bonus(bonus: int) -> void:
	score += maxi(0, bonus)


func lose_life() -> bool:
	# Retorna true quando a partida acabou.
	lives = GameLogic.apply_damage(lives)
	return GameLogic.is_game_over(lives)


func complete_level(time_left_seconds: float) -> int:
	var bonus := GameLogic.level_bonus(time_left_seconds)
	add_bonus(bonus)
	if score > high_score:
		high_score = score
		save_high_score()
	return bonus


func save_high_score() -> void:
	var config := ConfigFile.new()
	config.set_value("records", "high_score", high_score)
	config.save(SAVE_PATH)


func load_high_score() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		high_score = int(config.get_value("records", "high_score", 0))
