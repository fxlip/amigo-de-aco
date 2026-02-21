extends Node2D
class_name RobotSprite

## Exibe o sprite pixel art do robô (PNG gerado por tools/generate_sprites.py).
## Usa TEXTURE_FILTER_NEAREST para manter a estética retro nítida.

enum Type { ATOM, ZEUS }

const TEXTURE_PATHS := {
	Type.ATOM: "res://src/assets/sprites/atom.png",
	Type.ZEUS: "res://src/assets/sprites/zeus.png",
}

## Altura alvo do robô na tela em pixels.
## Ajuste este valor se quiser robôs maiores ou menores.
const TARGET_HEIGHT := 260.0

var robot_type: Type = Type.ATOM

var _sprite:   Sprite2D
var _bob_time: float = 0.0
var _base_y:   float = 0.0


func _ready() -> void:
	_base_y = position.y

	_sprite          = Sprite2D.new()
	_sprite.centered = false
	add_child(_sprite)

	var path: String = TEXTURE_PATHS[robot_type]

	if not ResourceLoader.exists(path):
		push_error(
			"[RobotSprite] PNG não encontrado: %s\n" % path +
			"Execute: python3 tools/generate_sprites.py"
		)
		return

	var tex := load(path) as Texture2D
	_sprite.texture = tex

	# Calcula a escala para que o robô tenha exatamente TARGET_HEIGHT pixels
	# na tela, independente do tamanho original do PNG.
	var s := TARGET_HEIGHT / float(tex.get_height())
	_sprite.scale = Vector2(s, s)

	# Sprites grandes ficam melhores com LINEAR; sprites de pixel art clássico
	# (pequenos, ampliados) ficam melhores com NEAREST.
	# Troque para TEXTURE_FILTER_NEAREST se o seu PNG for pixel art pequeno.
	if tex.get_height() < 200:
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	else:
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	# Centraliza horizontalmente; pés ficam em y=0 (origin do nó).
	_sprite.position = Vector2(
		-tex.get_width()  / 2.0 * s,
		-tex.get_height() * s
	)


func _process(delta: float) -> void:
	_bob_time += delta
	position.y = _base_y + sin(_bob_time * 2.2) * 3.5


# ─── Animações ──────────────────────────────────────────────────────────────

## Flash vermelho ao receber dano.
func play_hit() -> void:
	self.modulate = Color(2.0, 0.3, 0.3)
	await get_tree().create_timer(0.14).timeout
	self.modulate = Color.WHITE
	await get_tree().create_timer(0.06).timeout
	self.modulate = Color(2.0, 0.3, 0.3)
	await get_tree().create_timer(0.12).timeout
	self.modulate = Color.WHITE


## Soco: direction=1 para direita (jogador), -1 para esquerda (inimigo).
func play_punch(direction: int) -> void:
	var original_x := position.x
	var tween := create_tween()
	tween.tween_property(self, "position:x", original_x + direction * 52, 0.10) \
		.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position:x", original_x, 0.20) \
		.set_ease(Tween.EASE_IN)
	await tween.finished
