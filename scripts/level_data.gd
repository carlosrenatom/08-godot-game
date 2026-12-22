class_name LevelData
extends RefCounted
## Dados das 3 fases. Plataformas e moedas foram desenhadas para o
## alcance do pulo do jogador (altura máxima ~104 px, alcance ~210 px):
## degraus de no máximo 70 px de altura e vãos de no máximo 160 px.
## Chão principal em y = 500. O jogador nasce em (80, 400).

static func get_level(index: int) -> Dictionary:
	match index:
		1:
			return {
				"name": "Primeiro Passo",
				"width": 2000.0,
				"par_time": 90.0,
				"spawn": Vector2(80, 400),
				"goal": Vector2(1900, 420),
				"platforms": [
					Rect2(0, 500, 700, 40),
					Rect2(860, 500, 500, 40),
					Rect2(1520, 500, 480, 40),
					Rect2(300, 400, 140, 24),
					Rect2(560, 330, 140, 24),
					Rect2(1000, 400, 140, 24),
					Rect2(1240, 330, 140, 24),
					Rect2(1650, 400, 140, 24),
				],
				"coins": [
					Vector2(340, 360), Vector2(600, 290), Vector2(760, 460),
					Vector2(1040, 360), Vector2(1280, 290), Vector2(1450, 460),
					Vector2(1690, 360), Vector2(1850, 460),
				],
				"enemies": [
					{"pos": Vector2(450, 460), "min_x": 120.0, "max_x": 640.0, "speed": 60.0},
					{"pos": Vector2(1150, 460), "min_x": 900.0, "max_x": 1300.0, "speed": 70.0},
				],
			}
		2:
			return {
				"name": "Pulo em Sequência",
				"width": 2400.0,
				"par_time": 110.0,
				"spawn": Vector2(80, 400),
				"goal": Vector2(2300, 420),
				"platforms": [
					Rect2(0, 500, 520, 40),
					Rect2(680, 500, 420, 40),
					Rect2(1260, 500, 420, 40),
					Rect2(1840, 500, 560, 40),
					Rect2(260, 400, 120, 24),
					Rect2(480, 330, 120, 24),
					Rect2(820, 400, 120, 24),
					Rect2(1040, 330, 120, 24),
					Rect2(1400, 400, 120, 24),
					Rect2(1620, 330, 120, 24),
					Rect2(2000, 400, 120, 24),
					Rect2(2180, 330, 120, 24),
				],
				"coins": [
					Vector2(300, 360), Vector2(520, 290), Vector2(720, 460),
					Vector2(860, 360), Vector2(1080, 290), Vector2(1300, 460),
					Vector2(1440, 360), Vector2(1660, 290), Vector2(1760, 460),
					Vector2(2040, 360), Vector2(2220, 290), Vector2(2350, 460),
				],
				"enemies": [
					{"pos": Vector2(350, 460), "min_x": 60.0, "max_x": 480.0, "speed": 80.0},
					{"pos": Vector2(900, 460), "min_x": 720.0, "max_x": 1060.0, "speed": 90.0},
					{"pos": Vector2(2050, 460), "min_x": 1880.0, "max_x": 2340.0, "speed": 100.0},
				],
			}
		_:
			return {
				"name": "A Grande Escalada",
				"width": 2800.0,
				"par_time": 130.0,
				"spawn": Vector2(80, 400),
				"goal": Vector2(2700, 200),
				"platforms": [
					Rect2(0, 500, 480, 40),
					Rect2(640, 500, 380, 40),
					Rect2(1180, 500, 380, 40),
					Rect2(1720, 500, 380, 40),
					Rect2(2260, 500, 540, 40),
					Rect2(240, 400, 120, 24),
					Rect2(440, 330, 120, 24),
					Rect2(780, 400, 120, 24),
					Rect2(980, 330, 120, 24),
					Rect2(1320, 400, 120, 24),
					Rect2(1520, 330, 120, 24),
					Rect2(1860, 400, 120, 24),
					Rect2(2060, 330, 120, 24),
					Rect2(2300, 260, 120, 24),
					Rect2(2520, 200, 140, 24),
				],
				"coins": [
					Vector2(280, 360), Vector2(480, 290), Vector2(700, 460),
					Vector2(820, 360), Vector2(1020, 290), Vector2(1220, 460),
					Vector2(1360, 360), Vector2(1560, 290), Vector2(1680, 460),
					Vector2(1900, 360), Vector2(2100, 290), Vector2(2200, 460),
					Vector2(2340, 220), Vector2(2560, 160), Vector2(2650, 460),
					Vector2(2750, 160),
				],
				"enemies": [
					{"pos": Vector2(300, 460), "min_x": 40.0, "max_x": 440.0, "speed": 90.0},
					{"pos": Vector2(850, 460), "min_x": 680.0, "max_x": 980.0, "speed": 110.0},
					{"pos": Vector2(1450, 460), "min_x": 1220.0, "max_x": 1680.0, "speed": 110.0},
					{"pos": Vector2(1950, 460), "min_x": 1760.0, "max_x": 2060.0, "speed": 130.0},
				],
			}


static func level_count() -> int:
	return GameLogic.TOTAL_LEVELS
