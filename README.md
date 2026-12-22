# Aventura 2D — Jogo de Plataforma em Godot

Jogo de plataforma 2D: corra, pule, colete moedas, derrote inimigos pulando em cima deles e chegue ao portal no fim de cada fase. São 3 fases com dificuldade crescente, 3 vidas por partida e recorde salvo localmente.

## O que faz

- **Jogador**: andar para os lados, pular (com coyote time), gravidade e invencibilidade breve após levar dano.
- **Inimigos**: patrulham de um lado para o outro; tocar neles tira 1 vida, pular em cima deles dá 200 pontos.
- **Moedas**: cada moeda vale 100 pontos e balança no lugar até ser coletada.
- **Portal**: chegar ao portal conclui a fase e dá bônus por tempo restante (até +500).
- **Fases**: 3 fases — *Primeiro Passo*, *Pulo em Sequência* e *A Grande Escalada* — com mais moedas, inimigos mais rápidos e plataformas mais espaçadas.
- **HUD**: pontos, moedas, vidas, tempo e recorde na tela.
- **Telas**: menu inicial, pausa, vitória de fase, vitória do jogo e derrota, com reinício.
- **Recorde**: o maior placar é salvo localmente e aparece no menu.

## Controles

| Tecla | Ação |
| ----- | ---- |
| Setas ou A / D | Mover |
| Espaço, W ou Seta para cima | Pular |
| Esc | Pausar / continuar |

## Regras

- Você tem **3 vidas** por partida.
- Tocar um inimigo ou cair no vazio tira **1 vida** e volta ao início da fase.
- Zerar as vidas é **derrota**.
- Pular em cima do inimigo o derrota e dá **200 pontos**.
- Cada moeda vale **100 pontos**.
- Terminar a fase rápido dá bônus de até **+500 pontos**.
- Coletar todas as moedas não é obrigatório, mas soma pontos.

## Tecnologias

- **Godot 4.3** — motor, GDScript, cenas `.tscn`
- **GDScript** — lógica do jogador, inimigos, fases e regras
- **Sem assets externos** — os visuais são formas e cores desenhadas pelo próprio Godot (polígonos), então o repositório é leve e roda sem baixar nada além do Godot

## Como rodar

```bash
# 1. Baixe o Godot 4.3 em https://godotengine.org/download
# 2. Abra o Godot, clique em "Importar" e selecione a pasta deste projeto
#    (ou abra o arquivo project.godot)
# 3. Aperte F5 (ou o botão de play) para jogar
```

Sem editor, dá para validar o projeto pela linha de comando:

```bash
# Importar o projeto (gera o cache do editor)
godot --headless --import --quit

# Rodar os testes de lógica e de cenas
godot --headless -s tests/run_tests.gd

# Validação estrutural (Python, sem Godot)
python3 tests/validate_project.py
```

## Testes e verificação

- `tests/run_tests.gd` — testes em GDScript rodados sem interface gráfica: regras de pontos, dano, bônus, avanço de fase, dados das 3 fases (vãos entre plataformas dentro do alcance do pulo) e carregamento/instanciação das 6 cenas.
- `tests/validate_project.py` — validação estrutural: arquivos presentes e não vazios, `project.godot` válido e cenas no formato do Godot 4.
- O jogo em si não foi testado com partidas reais no editor gráfico neste ambiente (sem tela): a física e as colisões foram validadas pela checagem das cenas e pela lógica, mas vale jogar as 3 fases no editor antes de considerar a experiência final.

## Estrutura

```text
project.godot            # Configuração do Godot 4.3, cena principal e autoload
icon.svg                 # Ícone do projeto
scenes/
  main.tscn              # Menu principal
  level.tscn             # Fase genérica (montada a partir dos dados)
  player.tscn            # Jogador (CharacterBody2D)
  enemy.tscn             # Inimigo patrulha
  coin.tscn              # Moeda coletável
  goal.tscn              # Portal de fim de fase
scripts/
  game_state.gd          # Autoload: placar, vidas, fase atual e recorde
  game_logic.gd          # Regras puras (pontos, dano, bônus, avanço)
  level_data.gd          # Dados das 3 fases (plataformas, moedas, inimigos)
  level.gd               # Monta a fase, HUD, pausa, vitória e derrota
  player.gd              # Movimento, pulo, stomp e dano
  enemy.gd               # Patrulha e derrota por stomp
  coin.gd                # Coleta e animação
  goal.gd                # Portal
  main_menu.gd           # Menu principal
tests/
  run_tests.gd           # Testes GDScript (headless)
  validate_project.py    # Validação estrutural em Python
.github/workflows/ci.yml  # CI: validação, import do Godot e testes
```

## Créditos

- Motor: [Godot](https://github.com/godotengine/godot) (MIT)
- Este jogo foi feito com Godot 4.3 e GDScript.

## Licença

MIT — veja [LICENSE](LICENSE).
