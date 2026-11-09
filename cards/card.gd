extends Control

signal alternada(carta: Control, selecionada: bool)

enum Suit { VENTO, RAIO, GELO, FOGO }  # a ordem aqui define a ordem do sort

var suit: Suit
var value: int  # 1 a 13 (Ás = 1, ou 14 se quiser Ás alto)

const ELEVACAO := -20.0
const ESCALA := 1.0
const TAM_PIP := 16.0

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

@onready var _visual: Control = $Visual
@onready var _botao: Button = $Visual/Botao
@onready var _arte: TextureRect = $Visual/Arte
@onready var _pips: Control = $Visual/Pips
@onready var _cantos := [$Visual/CantoSup, $Visual/CantoInf]

var dados: CardData
var selecionada := false

func _ready() -> void:
	_botao.pressed.connect(_ao_apertar)

func configurar(d: CardData) -> void:
	dados = d
	var icone: Texture2D = ICONES[d.naipe]

	for canto in _cantos:
		canto.custom_minimum_size = Vector2(32, 40)
		
		var lbl_valor := canto.get_node("Valor") as Label
		lbl_valor.text = _rotulo(d.valor)
		lbl_valor.custom_minimum_size = Vector2(20, 0)
		
		var naipe_mini := canto.get_node("NaipeMini") as TextureRect
		naipe_mini.texture = icone
		naipe_mini.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		naipe_mini.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		naipe_mini.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		
		var é_carta_numerica_comum := d.valor >= 2 and d.valor <= 10
		if é_carta_numerica_comum:
			naipe_mini.modulate = Color(1, 1, 1, 0.0)
		else:
			naipe_mini.modulate = Color(1, 1, 1, 1.0)

	var canto_inf := $Visual/CantoInf as Control
	canto_inf.anchor_left = 1.0
	canto_inf.anchor_top = 1.0
	canto_inf.anchor_right = 1.0
	canto_inf.anchor_bottom = 1.0
	
	canto_inf.offset_left = 0.0
	canto_inf.offset_top = 0.0
	canto_inf.offset_right = 28.0
	canto_inf.offset_bottom = 40.0

	var arte := _buscar_arte(d)
	_arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_arte.texture = arte
	_arte.visible = arte != null
	_pips.visible = arte == null
	
	if arte == null:
		_montar_pips(d.valor, icone)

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
	for pos: Vector2 in LAYOUT_PIPS.get(valor, []):
		var pip := TextureRect.new()
		pip.texture = icone
		pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.anchor_left = pos.x
		pip.anchor_right = pos.x
		pip.anchor_top = pos.y
		pip.anchor_bottom = pos.y
		pip.offset_left = -TAM_PIP / 2
		pip.offset_right = TAM_PIP / 2
		pip.offset_top = -TAM_PIP / 2
		pip.offset_bottom = TAM_PIP / 2
		pip.pivot_offset = Vector2(TAM_PIP, TAM_PIP) / 2
		
		_pips.add_child(pip)

func _ao_apertar() -> void:
	selecionada = not selecionada
	_visual.pivot_offset = _visual.size / 2
	_visual.position.y = ELEVACAO if selecionada else 0.0
	_visual.scale = Vector2.ONE * (ESCALA if selecionada else 1.0)
	z_index = 1 if selecionada else 0
	alternada.emit(self, selecionada)
