extends Control

signal concluida(arranjo: Array[CardData])

@export var cena_carta: PackedScene    # card.tscn
@export var cena_slot: PackedScene     # slot_no.tscn

@onready var _trilho: HBoxContainer = $Centro/Painel/Caixa/Trilho
@onready var _btn_confirmar: Button = $Centro/Painel/Caixa/Botoes/BtnConfirmar

func _ready() -> void:
	_btn_confirmar.pressed.connect(_ao_confirmar)

func _abrir(cartas: Array[CardData]) -> void:
	for d in cartas:
		var s = cena_slot.instantiate()
		_trilho.add_child(s)
		s.configurar(d, cena_carta)
		s.soltou_sobre.connect(_ao_soltar)

func _ao_soltar(origem: Control, destino: Control) -> void:
	_trilho.move_child(origem, destino.get_index())

func _ao_confirmar() -> void:
	var arranjo: Array[CardData] = []
	for s in _trilho.get_children():
		arranjo.append(s.dados)
	concluida.emit(arranjo)
