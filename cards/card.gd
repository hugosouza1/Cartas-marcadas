extends Control

signal alternada(carta: Control, selecionada: bool)

const PASTA_SPRITES := "res://assets/sprites/cards/padrao/"

enum Suit { VENTO, RAIO, GELO, FOGO }

var suit: Suit
var value: int

const TAMANHO_CARTA := Vector2(106.0, 148.0)
const ELEVACAO_SELECIONADA := -28.0
const ELEVACAO_HOVER := -12.0
const ESCALA_SELECIONADA := 1.08
const ESCALA_HOVER := 1.04
const TAM_PIP := 17.0

const L := 0.0
const C := 0.5
const R := 1.0

const LAYOUT_PIPS := {
	1:  [Vector2(C, 0.5)],
	2:  [Vector2(C, 0), Vector2(C, 1)],
	3:  [Vector2(C, 0), Vector2(C, 0.5), Vector2(C, 1)],
	4:  [Vector2(L, 0), Vector2(R, 0), Vector2(L, 1), Vector2(R, 1)],
	5:  [Vector2(L, 0), Vector2(R, 0), Vector2(C, 0.5), Vector2(L, 1), Vector2(R, 1)],
	6:  [Vector2(L, 0), Vector2(R, 0), Vector2(L, 0.5), Vector2(R, 0.5), Vector2(L, 1), Vector2(R, 1)],
	7:  [Vector2(L, 0), Vector2(R, 0), Vector2(C, 0.25), Vector2(L, 0.5), Vector2(R, 0.5), Vector2(L, 1), Vector2(R, 1)],
	8:  [Vector2(L, 0), Vector2(R, 0), Vector2(C, 0.25), Vector2(L, 0.5), Vector2(R, 0.5), Vector2(C, 0.75), Vector2(L, 1), Vector2(R, 1)],
	9:  [Vector2(L, 0), Vector2(R, 0), Vector2(L, 0.33), Vector2(R, 0.33), Vector2(C, 0.5), Vector2(L, 0.67), Vector2(R, 0.67), Vector2(L, 1), Vector2(R, 1)],
	10: [Vector2(L, 0), Vector2(R, 0), Vector2(C, 0.17), Vector2(L, 0.33), Vector2(R, 0.33), Vector2(L, 0.67), Vector2(R, 0.67), Vector2(C, 0.83), Vector2(L, 1), Vector2(R, 1)],
}

const ICONES := {
	CardData.Naipe.VENTO: preload("res://assets/sprites/suits/wind.png"),
	CardData.Naipe.RAIO:  preload("res://assets/sprites/suits/lightning.png"),
	CardData.Naipe.GELO:  preload("res://assets/sprites/suits/ice.png"),
	CardData.Naipe.FOGO:  preload("res://assets/sprites/suits/fire.png"),
}

const CORES_NAIPE := {
	CardData.Naipe.VENTO: Color(0.10, 0.58, 0.30),
	CardData.Naipe.RAIO:  Color(0.82, 0.55, 0.05),
	CardData.Naipe.GELO:  Color(0.12, 0.48, 0.85),
	CardData.Naipe.FOGO:  Color(0.85, 0.15, 0.15),
}

@onready var _visual: Control = $Visual
@onready var _botao: Button = $Visual/Botao
@onready var _arte: TextureRect = $Visual/Arte
@onready var _pips: Control = $Visual/Container/PipesMargin/Pips
@onready var _cantos := [$Visual/Container/CantoSup, $Visual/Container/EspacoCantoInf/CantoInf]

var dados: CardData
var selecionada := false
var _hover := false
var _tween_anim: Tween
var _moldura: Panel
var _estilo_normal: StyleBoxFlat
var _estilo_selecionada: StyleBoxFlat

func _ready() -> void:
	_aplicar_dimensoes()
	_criar_moldura()
	_botao.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_botao.pressed.connect(_ao_apertar)
	_botao.mouse_entered.connect(_ao_mouse_entrar)
	_botao.mouse_exited.connect(_ao_mouse_sair)

func _aplicar_dimensoes() -> void:
	custom_minimum_size = TAMANHO_CARTA
	custom_maximum_size = TAMANHO_CARTA
	size = TAMANHO_CARTA
	if is_instance_valid(_visual):
		_visual.set_anchors_preset(Control.PRESET_FULL_RECT)
		_visual.size = TAMANHO_CARTA

func _criar_moldura() -> void:
	_moldura = Panel.new()
	_moldura.set_anchors_preset(Control.PRESET_FULL_RECT)
	_moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_estilo_normal = StyleBoxFlat.new()
	_estilo_normal.bg_color = Color(0, 0, 0, 0)
	_estilo_normal.border_color = Color(0.18, 0.22, 0.30, 0.85)
	_estilo_normal.set_border_width_all(2)
	_estilo_normal.set_corner_radius_all(0)

	_estilo_selecionada = _estilo_normal.duplicate()
	_estilo_selecionada.border_color = Color(0.95, 0.72, 0.12, 1.0)
	_estilo_selecionada.set_border_width_all(3)

	_moldura.add_theme_stylebox_override("panel", _estilo_normal)
	_visual.add_child(_moldura)

#func configurar(d: CardData) -> void:
	#_aplicar_dimensoes()
	#dados = d
	#var icone: Texture2D = ICONES[d.naipe]
	#var cor_naipe: Color = CORES_NAIPE.get(d.naipe, Color.BLACK)
#
	#for canto in _cantos:
		#canto.custom_minimum_size = Vector2(32, 48)
#
		#var lbl_valor := canto.get_node("Valor") as Label
		#lbl_valor.text = _rotulo(d.valor)
		#lbl_valor.custom_minimum_size = Vector2(26, 0)
		#lbl_valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		## Sobrescreve o vermelho fixo da cena pela cor do elemento da carta
		#lbl_valor.label_settings = null
		#lbl_valor.add_theme_color_override("font_color", cor_naipe)
		#lbl_valor.add_theme_font_size_override("font_size", 20)
#
		#var naipe_mini := canto.get_node("NaipeMini") as TextureRect
		#naipe_mini.texture = icone
		#naipe_mini.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		#naipe_mini.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		#naipe_mini.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		#var comum := d.valor >= 2 and d.valor <= 10
		#naipe_mini.visible = not comum
		#naipe_mini.modulate = Color(1, 1, 1, 0.0 if comum else 1.0)
#
	#var arte := _buscar_arte(d)
	#_arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	#_arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	#_arte.texture = arte
	#_arte.visible = arte != null
	#_pips.visible = arte == null
#
	#if arte == null:
		#call_deferred("_montar_pips", d.valor, icone)

func configurar(d: CardData) -> void:
	_aplicar_dimensoes()
	dados = d

	var caminho := PASTA_SPRITES + "%d_%d.png" % [d.valor, d.naipe]

	if ResourceLoader.exists(caminho):
		_arte.texture = load(caminho)
		_arte.visible = true
		_arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	else:
		push_warning("Sprite da carta não encontrado: " + caminho)
		_arte.texture = null
		_arte.visible = false


func _rotulo(valor: int) -> String:
	match valor:
		1: return "A"
		11: return "J"
		12: return "Q"
		13: return "K"
		_: return str(valor)

func _buscar_arte(d: CardData) -> Texture2D:
	var caminho := "res://cards/art/%d_%d.png" % [d.valor, d.naipe]
	return load(caminho) if ResourceLoader.exists(caminho) else null

func _montar_pips(valor: int, icone: Texture2D) -> void:
	for filho in _pips.get_children():
		filho.queue_free()

	var layout = LAYOUT_PIPS.get(valor, [])
	if layout.is_empty():
		return

	var tamanho_container := _pips.size
	if tamanho_container.x < 10.0 or tamanho_container.y < 10.0:
		tamanho_container = Vector2(54.0, 118.0)

	for pos: Vector2 in layout:
		var pip := TextureRect.new()
		pip.texture = icone
		pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE

		pip.custom_minimum_size = Vector2(TAM_PIP, TAM_PIP)
		pip.size = Vector2(TAM_PIP, TAM_PIP)
		var margem_x := TAM_PIP / 2.0
		var margem_y := TAM_PIP / 2.0
		var posX := lerpf(margem_x, tamanho_container.x - margem_x, pos.x)
		var posY := lerpf(margem_y, tamanho_container.y - margem_y, pos.y)
		pip.position = Vector2(posX - (TAM_PIP / 2.0), posY - (TAM_PIP / 2.0))
		_pips.add_child(pip)

func _ao_mouse_entrar() -> void:
	_hover = true
	_atualizar_visual()

func _ao_mouse_sair() -> void:
	_hover = false
	_atualizar_visual()

func _ao_apertar() -> void:
	selecionada = not selecionada
	_atualizar_visual()
	alternada.emit(self, selecionada)

func _atualizar_visual() -> void:
	_visual.pivot_offset = _visual.size / 2.0
	z_index = 2 if selecionada else (1 if _hover else 0)

	if is_instance_valid(_moldura):
		_moldura.add_theme_stylebox_override("panel", _estilo_selecionada if selecionada else _estilo_normal)

	var alvo_y := 0.0
	var alvo_escala := 1.0
	var alvo_rot := 0.0

	if selecionada:
		alvo_y = ELEVACAO_SELECIONADA
		alvo_escala = ESCALA_SELECIONADA
	elif _hover:
		alvo_y = ELEVACAO_HOVER
		alvo_escala = ESCALA_HOVER
		alvo_rot = deg_to_rad(2.5)

	if _tween_anim and _tween_anim.is_valid():
		_tween_anim.kill()

	_tween_anim = create_tween().set_parallel(true)
	_tween_anim.tween_property(_visual, "position:y", alvo_y, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween_anim.tween_property(_visual, "scale", Vector2.ONE * alvo_escala, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween_anim.tween_property(_visual, "rotation", alvo_rot, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)



# Na loja a carta não fica "levantada" depois do clique
func desmarcar() -> void:
	selecionada = false
	_atualizar_visual()

# Cinza e sem clique quando não dá pra comprar
func definir_habilitada(ativa: bool) -> void:
	_botao.disabled = not ativa
	_visual.modulate = Color.WHITE if ativa else Color(0.5, 0.5, 0.5, 0.8)
