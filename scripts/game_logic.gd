class_name GameLogic
extends RefCounted
## Regras puras do jogo, sem dependência de nós ou do autoload.
## Tudo aqui é testável sem rodar uma cena (ver tests/run_tests.gd).

const COIN_VALUE := 100
const STOMP_VALUE := 200
const LEVEL_BONUS := 500
const MAX_LIVES := 3
const TOTAL_LEVELS := 3


static func coin_score(coins: int) -> int:
	return maxi(0, coins) * COIN_VALUE


static func stomp_score(stomps: int) -> int:
	return maxi(0, stomps) * STOMP_VALUE


static func apply_damage(lives: int) -> int:
	return maxi(0, lives - 1)


static func is_game_over(lives: int) -> bool:
	return lives <= 0


static func level_bonus(time_left_seconds: float) -> int:
	# Bônus por terminar a fase rápido: até LEVEL_BONUS pontos.
	var bonus := int(LEVEL_BONUS * clampf(time_left_seconds / 60.0, 0.0, 1.0))
	return bonus


static func total_score(coins: int, stomps: int, bonuses: int) -> int:
	return coin_score(coins) + stomp_score(stomps) + bonuses


static func next_level(current: int) -> int:
	if current >= TOTAL_LEVELS:
		return -1
	return current + 1


static func has_next_level(current: int) -> bool:
	return current < TOTAL_LEVELS


static func clamp_lives(lives: int) -> int:
	return clampi(lives, 0, MAX_LIVES)


static func format_time(seconds: float) -> String:
	var total := maxi(0, int(seconds))
	var minutes := total / 60
	var secs := total % 60
	return "%02d:%02d" % [minutes, secs]
