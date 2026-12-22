#!/usr/bin/env python3
"""Validação estrutural do projeto Godot (sem precisar do editor).

Uso: python3 tests/validate_project.py
Verifica: arquivos existem e não estão vazios, README sem menções
proibidas, project.godot válido e cenas no formato do Godot 4.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FORBIDDEN = ["facul" + "dade", "projeto " + "9", "top " + "10", "gu" + "ia"]

REQUIRED = [
    "project.godot",
    "README.md",
    "LICENSE",
    ".gitignore",
    "icon.svg",
    "scripts/game_state.gd",
    "scripts/game_logic.gd",
    "scripts/level_data.gd",
    "scripts/level.gd",
    "scripts/player.gd",
    "scripts/enemy.gd",
    "scripts/coin.gd",
    "scripts/goal.gd",
    "scripts/main_menu.gd",
    "scenes/main.tscn",
    "scenes/level.tscn",
    "scenes/player.tscn",
    "scenes/enemy.tscn",
    "scenes/coin.tscn",
    "scenes/goal.tscn",
    "tests/run_tests.gd",
    ".github/workflows/ci.yml",
]

failures = []

for rel in REQUIRED:
    path = ROOT / rel
    if not path.exists():
        failures.append(f"falta o arquivo: {rel}")
    elif path.stat().st_size == 0:
        failures.append(f"arquivo vazio: {rel}")

# README limpo.
readme = (ROOT / "README.md").read_text(encoding="utf-8")
for word in FORBIDDEN:
    if word in readme.lower():
        failures.append(f"README contém termo proibido: {word}")

# project.godot: cena principal e autoload.
godot = (ROOT / "project.godot").read_text(encoding="utf-8")
for needle in ['run/main_scene="res://scenes/main.tscn"',
               'GameState="*res://scripts/game_state.gd"',
               'config/features=PackedStringArray("4.3"']:
    if needle not in godot:
        failures.append(f"project.godot sem: {needle}")

# Cenas no formato do Godot 4.
for scene in (ROOT / "scenes").glob("*.tscn"):
    text = scene.read_text(encoding="utf-8")
    if not text.startswith("[gd_scene") or "format=3" not in text.split("\n")[0]:
        failures.append(f"cena fora do formato Godot 4: {scene.name}")
    for script in re.findall(r'path="(res://scripts/[^"]+\.gd)"', text):
        if not (ROOT / script.replace("res://", "")).exists():
            failures.append(f"cena {scene.name} aponta para script inexistente: {script}")

# Scripts GDScript: extensão e classe/extends válidos.
for script in (ROOT / "scripts").glob("*.gd"):
    text = script.read_text(encoding="utf-8")
    if "extends " not in text and "class_name " not in text:
        failures.append(f"script sem extends/class_name: {script.name}")

if failures:
    print(f"{len(failures)} problema(s):")
    for item in failures:
        print(f"  - {item}")
    sys.exit(1)

print(f"OK: {len(REQUIRED)} arquivos verificados, README limpo, cenas no formato Godot 4.")
