extends Control

@export var cena_carta: PackedScene    # card.tscn
#@export var cena_slot: PackedScene     # slot_no.tscn

const CENA_SLOT = preload("res://cards/slot_no.tscn")
 
@onready var _container_trilhos: HBoxContainer = $Centro/Painel/Caixa/Trilho

var trilhos_dict: Dictionary = {}

func _abrir(quantidade_trilhos: int, cartas: Array[CardData]) -> void:
	for child in _container_trilhos.get_children():
		child.queue_free()
	trilhos_dict.clear()

	for i in range(quantidade_trilhos):
		var trilho_vert = VBoxContainer.new()
		trilho_vert.name = "Trilho_%d" % i
		trilho_vert.add_theme_constant_override("separation", -100)
		
		_container_trilhos.add_child(trilho_vert)
		trilhos_dict[i] = trilho_vert

	for d in cartas:
		var indice_trilho = d.valor % quantidade_trilhos
		if trilhos_dict.has(indice_trilho):
			_adicionar_carta_ao_trilho(trilhos_dict[indice_trilho], d)

func _adicionar_carta_ao_trilho(trilho_vert: VBoxContainer, d: CardData) -> void:
	var s = CENA_SLOT.instantiate()
	trilho_vert.add_child(s)
	s.configurar(d, cena_carta)
	
	s.move_to_front()

func _obter_arranjo() -> Dictionary:
	var hash_final: Dictionary = {}
	
	for chave in trilhos_dict.keys():
		var trilho_vert: VBoxContainer = trilhos_dict[chave]
		var lista_cartas: Array[CardData] = []
		
		for s in trilho_vert.get_children():
			if "dados" in s and s.dados != null:
				lista_cartas.append(s.dados)
				
		hash_final[chave] = lista_cartas
	return hash_final
