extends Node2D

## Cena principal do alpha — arena de combate visual do Amigo de Aço.
## Toda a interface é construída via código para facilitar iteração.

# --- Layout ---
const SW := 1280
const SH := 720
const PLAYER_X := 290
const ENEMY_X  := 990
const ROBOT_Y  := 490   # posição dos pés dos robôs

# --- Nós da UI ---
var _player_hp_bar:   ProgressBar
var _enemy_hp_bar:    ProgressBar
var _player_hp_label: Label
var _enemy_hp_label:  Label
var _combat_log:      RichTextLabel
var _attack_btn:      Button
var _restart_btn:     Button
var _status_label:    Label
var _turn_label:      Label
var _player_sprite:   RobotSprite
var _enemy_sprite:    RobotSprite

# --- Dados ---
var _player: RobotData
var _enemy:  RobotData
var _player_max_hp: int
var _enemy_max_hp:  int

# --- Estado ---
var _combat:      CombatManager
var _busy:        bool = false
var _combat_over: bool = false


func _ready() -> void:
	_load_robot_data()
	_build_background()
	_build_player_side()
	_build_enemy_side()
	_build_vs_label()
	_build_combat_log()
	_build_buttons()
	_start_combat()


# =============================================================
# CARREGAMENTO DE DADOS
# =============================================================

func _load_robot_data() -> void:
	# .duplicate() garante que não modificamos os arquivos .tres originais
	_player = (load("res://src/resources/Bonzinho.tres") as RobotData).duplicate()
	_enemy  = (load("res://src/resources/Malzao.tres")  as RobotData).duplicate()
	_player_max_hp = _player.health
	_enemy_max_hp  = _enemy.health


# =============================================================
# CONSTRUÇÃO DA CENA
# =============================================================

func _build_background() -> void:
	# Fundo escuro (arena sci-fi)
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.06, 0.10)
	bg.size  = Vector2(SW, SH)
	add_child(bg)

	# Linhas decorativas horizontais
	for i in 7:
		var line := ColorRect.new()
		line.color    = Color(0.10, 0.10, 0.16)
		line.position = Vector2(0, i * 110)
		line.size     = Vector2(SW, 1)
		add_child(line)

	# Holofotes (spotlight) de cada lado
	_add_spotlight(PLAYER_X, Color(0.2, 0.5, 1.0, 0.06))
	_add_spotlight(ENEMY_X,  Color(1.0, 0.3, 0.3, 0.06))

	# Piso da arena
	var floor_fill := ColorRect.new()
	floor_fill.color    = Color(0.10, 0.10, 0.16)
	floor_fill.position = Vector2(0, ROBOT_Y + 4)
	floor_fill.size     = Vector2(SW, SH - ROBOT_Y - 4)
	add_child(floor_fill)

	# Linha de brilho do piso
	var floor_glow := ColorRect.new()
	floor_glow.color    = Color(0.0, 0.55, 0.9)
	floor_glow.position = Vector2(0, ROBOT_Y + 2)
	floor_glow.size     = Vector2(SW, 3)
	add_child(floor_glow)

	# Título do jogo
	var title := _make_label("⚡  AMIGO DE AÇO  ⚡", 28, Color(0.0, 0.9, 1.0))
	title.position              = Vector2(SW / 2.0 - 220, 12)
	title.size                  = Vector2(440, 38)
	title.horizontal_alignment  = HORIZONTAL_ALIGNMENT_CENTER


func _add_spotlight(cx: float, color: Color) -> void:
	var spot := ColorRect.new()
	spot.color    = color
	spot.position = Vector2(cx - 180, ROBOT_Y - 460)
	spot.size     = Vector2(360, 460)
	add_child(spot)


func _build_player_side() -> void:
	# Sprite do robô do jogador
	_player_sprite             = RobotSprite.new()
	_player_sprite.robot_type  = RobotSprite.Type.ATOM
	_player_sprite.position    = Vector2(PLAYER_X, ROBOT_Y)
	add_child(_player_sprite)

	# Painel de stats — lado esquerdo
	var panel_x := 30.0

	var name_lbl := _make_label(_player.robot_name, 22, Color(0.80, 0.88, 0.95))
	name_lbl.position             = Vector2(panel_x, 55)
	name_lbl.size                 = Vector2(270, 30)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_player_hp_bar = _make_hp_bar(
		Vector2(panel_x, 90), 270, _player_max_hp, Color(0.55, 0.68, 0.80)
	)

	_player_hp_label = _make_label(str(_player.health) + " / " + str(_player_max_hp), 14, Color(0.75, 0.9, 1.0))
	_player_hp_label.position             = Vector2(panel_x, 116)
	_player_hp_label.size                 = Vector2(270, 20)
	_player_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _build_enemy_side() -> void:
	# Sprite do robô inimigo (virado para a esquerda)
	_enemy_sprite            = RobotSprite.new()
	_enemy_sprite.robot_type = RobotSprite.Type.ZEUS
	_enemy_sprite.position   = Vector2(ENEMY_X, ROBOT_Y)
	_enemy_sprite.scale.x    = -1.0
	add_child(_enemy_sprite)

	# Painel de stats — lado direito
	var panel_x := SW - 300.0

	var name_lbl := _make_label(_enemy.robot_name, 22, Color(1.00, 0.82, 0.20))
	name_lbl.position             = Vector2(panel_x, 55)
	name_lbl.size                 = Vector2(270, 30)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_enemy_hp_bar = _make_hp_bar(
		Vector2(panel_x, 90), 270, _enemy_max_hp, Color(0.80, 0.62, 0.00)
	)

	_enemy_hp_label = _make_label(str(_enemy.health) + " / " + str(_enemy_max_hp), 14, Color(1.0, 0.88, 0.55))
	_enemy_hp_label.position             = Vector2(panel_x, 116)
	_enemy_hp_label.size                 = Vector2(270, 20)
	_enemy_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _build_vs_label() -> void:
	var vs := _make_label("VS", 44, Color(1.0, 0.85, 0.0))
	vs.position             = Vector2(SW / 2.0 - 40, 300)
	vs.size                 = Vector2(80, 55)
	vs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# Label de status (vitória / derrota) — escondido no início
	_status_label = _make_label("", 54, Color(1.0, 0.9, 0.0))
	_status_label.position             = Vector2(SW / 2.0 - 320, ROBOT_Y - 220)
	_status_label.size                 = Vector2(640, 70)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _build_combat_log() -> void:
	var LOG_Y    := 506.0
	var LOG_H    := 120.0
	var LOG_X    := 35.0
	var LOG_W    := SW - 70.0

	var log_bg := ColorRect.new()
	log_bg.color    = Color(0.04, 0.04, 0.08)
	log_bg.position = Vector2(LOG_X, LOG_Y)
	log_bg.size     = Vector2(LOG_W, LOG_H)
	add_child(log_bg)

	var log_border := ColorRect.new()
	log_border.color    = Color(0.0, 0.48, 0.78)
	log_border.position = Vector2(LOG_X, LOG_Y)
	log_border.size     = Vector2(LOG_W, 2)
	add_child(log_border)

	_combat_log = RichTextLabel.new()
	_combat_log.position       = Vector2(LOG_X + 8, LOG_Y + 5)
	_combat_log.size           = Vector2(LOG_W - 16, LOG_H - 8)
	_combat_log.bbcode_enabled = true
	_combat_log.scroll_following = true
	_combat_log.add_theme_font_size_override("normal_font_size", 14)
	add_child(_combat_log)


func _build_buttons() -> void:
	# Botão de atacar
	_attack_btn          = Button.new()
	_attack_btn.text     = "⚡   ATACAR!"
	_attack_btn.position = Vector2(SW / 2.0 - 115, 636)
	_attack_btn.size     = Vector2(230, 52)
	_attack_btn.pressed.connect(_on_attack_pressed)
	_style_attack_button(_attack_btn)
	add_child(_attack_btn)

	# Botão de reiniciar (oculto inicialmente)
	_restart_btn          = Button.new()
	_restart_btn.text     = "JOGAR NOVAMENTE"
	_restart_btn.position = Vector2(SW / 2.0 - 130, 636)
	_restart_btn.size     = Vector2(260, 52)
	_restart_btn.visible  = false
	_restart_btn.pressed.connect(_restart_game)
	add_child(_restart_btn)

	# Label do turno
	_turn_label = _make_label("Sua vez de atacar!", 17, Color(0.0, 1.0, 0.55))
	_turn_label.position             = Vector2(SW / 2.0 - 160, 696)
	_turn_label.size                 = Vector2(320, 24)
	_turn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


# =============================================================
# LÓGICA DE COMBATE
# =============================================================

func _start_combat() -> void:
	_combat              = CombatManager.new()
	_combat.player_robot = _player
	_combat.enemy_robot  = _enemy

	# Conectar sinais ANTES de add_child — o _ready() do CombatManager
	# chama start_combat() automaticamente e emitiria sinais antes da conexão.
	_combat.combat_log.connect(_on_combat_log)
	_combat.combat_finished.connect(_on_combat_finished)

	add_child(_combat)  # aqui _ready() é chamado e start_combat() é disparado

	_log_msg("[color=cyan]🤖 " + _player.robot_name + "  vs  " + _enemy.robot_name + " — FIGHT![/color]")


func _on_attack_pressed() -> void:
	if _busy or _combat_over:
		return

	_busy = true
	_attack_btn.disabled = true
	_turn_label.text     = ""

	# --- Turno do Jogador ---
	await _execute_player_turn()

	if _combat_over:
		_busy = false
		return

	# --- Pausa dramática antes do inimigo ---
	_turn_label.text = "Inimigo atacando..."
	await get_tree().create_timer(0.6).timeout

	# --- Turno do Inimigo ---
	await _execute_enemy_turn()

	if not _combat_over:
		_attack_btn.disabled = false
		_turn_label.text     = "Sua vez de atacar!"

	_busy = false


func _execute_player_turn() -> void:
	var hp_before := _enemy.health

	await _player_sprite.play_punch(1)
	_combat.execute_attack(_player, _enemy)

	var damage := hp_before - maxi(0, _enemy.health)
	await _enemy_sprite.play_hit()
	_show_damage_number(Vector2(ENEMY_X, ROBOT_Y - 130), damage, false)
	_update_hp_bars()


func _execute_enemy_turn() -> void:
	var hp_before := _player.health

	await _enemy_sprite.play_punch(-1)
	_combat.execute_attack(_enemy, _player)

	var damage := hp_before - maxi(0, _player.health)
	await _player_sprite.play_hit()
	_show_damage_number(Vector2(PLAYER_X, ROBOT_Y - 130), damage, true)
	_update_hp_bars()


func _update_hp_bars() -> void:
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_player_hp_bar, "value", maxi(0, _player.health), 0.35)
	tw.tween_property(_enemy_hp_bar,  "value", maxi(0, _enemy.health),  0.35)

	_player_hp_label.text = str(maxi(0, _player.health)) + " / " + str(_player_max_hp)
	_enemy_hp_label.text  = str(maxi(0, _enemy.health))  + " / " + str(_enemy_max_hp)


func _show_damage_number(pos: Vector2, damage: int, is_player_hit: bool) -> void:
	var lbl := Label.new()
	lbl.text     = "-" + str(damage)
	lbl.position = pos + Vector2(-25, 0)
	lbl.size     = Vector2(80, 45)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 38)

	var dmg_color := Color(1.0, 0.25, 0.2) if is_player_hit else Color(1.0, 0.8, 0.1)
	lbl.add_theme_color_override("font_color", dmg_color)
	add_child(lbl)

	var tw := create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 90, 0.75).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.75)
	await tw.finished
	lbl.queue_free()


func _on_combat_log(msg: String) -> void:
	_log_msg("[color=#cccccc]› " + msg + "[/color]")


func _on_combat_finished(winner_name: String) -> void:
	_combat_over = true
	_attack_btn.visible  = false
	_turn_label.text     = ""

	if winner_name == _player.robot_name:
		_status_label.text = "🏆  VOCÊ GANHOU!"
		_status_label.add_theme_color_override("font_color", Color(0.0, 1.0, 0.55))
		_log_msg("[color=lime]🏆 " + winner_name + " venceu! AMIGO DE AÇO![/color]")
	else:
		_status_label.text = "💥  VOCÊ PERDEU!"
		_status_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		_log_msg("[color=red]💥 " + winner_name + " venceu. Treine mais e volte![/color]")

	_restart_btn.visible = true


func _restart_game() -> void:
	get_tree().reload_current_scene()


# =============================================================
# UTILITÁRIOS DE UI
# =============================================================

func _log_msg(text: String) -> void:
	_combat_log.append_text(text + "\n")


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	add_child(lbl)
	return lbl


func _make_hp_bar(pos: Vector2, width: float, max_val: int, bar_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.position      = pos
	bar.size          = Vector2(width, 22)
	bar.max_value     = max_val
	bar.value         = max_val
	bar.show_percentage = false

	var fill := StyleBoxFlat.new()
	fill.bg_color               = bar_color
	fill.corner_radius_top_left    = 4
	fill.corner_radius_top_right   = 4
	fill.corner_radius_bottom_left  = 4
	fill.corner_radius_bottom_right = 4
	bar.add_theme_stylebox_override("fill", fill)

	var bg := StyleBoxFlat.new()
	bg.bg_color               = Color(0.08, 0.08, 0.14)
	bg.corner_radius_top_left    = 4
	bg.corner_radius_top_right   = 4
	bg.corner_radius_bottom_left  = 4
	bg.corner_radius_bottom_right = 4
	bar.add_theme_stylebox_override("background", bg)

	add_child(bar)
	return bar


func _style_attack_button(btn: Button) -> void:
	for style_name in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		match style_name:
			"normal":   sb.bg_color = Color(0.10, 0.38, 0.80)
			"hover":    sb.bg_color = Color(0.15, 0.52, 1.00)
			"pressed":  sb.bg_color = Color(0.05, 0.22, 0.55)
			"disabled": sb.bg_color = Color(0.14, 0.14, 0.20)
		sb.corner_radius_top_left    = 9
		sb.corner_radius_top_right   = 9
		sb.corner_radius_bottom_left  = 9
		sb.corner_radius_bottom_right = 9
		btn.add_theme_stylebox_override(style_name, sb)

	btn.add_theme_font_size_override("font_size", 22)
	btn.add_theme_color_override("font_color", Color.WHITE)
