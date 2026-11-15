extends Control

@export var cena_carta: PackedScene    # card.tscn
#@export var cena_slot: PackedScene     # slot_no.tscn
const CENA_SLOT = preload("res://cards/slot_no.tscn")

@onready var _trilho: HBoxContainer = $Container/Caixa/Trilho

func _abrir(cartas: Array[CardData]) -> void:
	for child in _trilho.get_children():
		child.queue_free()
	
	for d in cartas:
		var s = CENA_SLOT.instantiate()
		_trilho.add_child(s)
		s.configurar(d, cena_carta)
		s.soltou_sobre.connect(_ao_soltar)

func _ao_soltar(origem: Control, destino: Control) -> void:
	_trilho.move_child(origem, destino.get_index())
