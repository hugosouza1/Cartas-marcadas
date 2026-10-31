extends Control

signal concluida(arranjo: Dictionary)

@export var cena_carta: PackedScene    # card.tscn
@export var cena_slot: PackedScene     # slot_no.tscn

@onready var _container_trilhos: HBoxContainer = $Centro/Painel/Caixa/Trilho
@onready var _btn_confirmar: Button = $Centro/Painel/Caixa/Botoes/BtnConfirmar

var trilhos_dict: Dictionary = {}

func _ready() -> void:
	_btn_confirmar.pressed.connect(_ao_confirmar)

func _abrir(quantidade_trilhos: int, cartas: Array[CardData]) -> void:
	for child in _container_trilhos.get_children():
		child.queue_free()
	trilhos_dict.clear()

	for i in range(quantidade_trilhos):
		var trilho_vert = VBoxContainer.new()
		trilho_vert.name = "Trilho_%d" % i
		
		# TRUQUE DO EMPILHAMENTO: 
		# Um separation negativo faz as cartas subirem e entrarem umas por baixo das outras.
		# Como sua carta tem 140px de altura, um separation de -100 deixa apenas 40px visíveis de cada carta!
		trilho_vert.add_theme_constant_override("separation", -100)
		
		_container_trilhos.add_child(trilho_vert)
		trilhos_dict[i] = trilho_vert

	for d in cartas:
		var indice_trilho = d.valor % quantidade_trilhos
		if trilhos_dict.has(indice_trilho):
			_adicionar_carta_ao_trilho(trilhos_dict[indice_trilho], d)

func _adicionar_carta_ao_trilho(trilho_vert: VBoxContainer, d: CardData) -> void:
	var s = cena_slot.instantiate()
	trilho_vert.add_child(s)
	s.configurar(d, cena_carta)
	
	# Garante que as cartas adicionadas por último fiquem visualmente por cima (última na árvore desenha por último)
	s.move_to_front()
	
	if s.has_signal("soltou_sobre"):
		s.soltou_sobre.connect(func(origem, destino): _ao_soltar(origem, destino, trilho_vert))

func _ao_soltar(origem: Control, destino: Control, trilho_atual: VBoxContainer) -> void:
	trilho_atual.move_child(origem, destino.get_index())
	# Atualiza a ordem de desenho após mover
	for child in trilho_atual.get_children():
		child.move_to_front()

func _ao_confirmar() -> void:
	var hash_final: Dictionary = {}
	
	for chave in trilhos_dict.keys():
		var trilho_vert: VBoxContainer = trilhos_dict[chave]
		var lista_cartas: Array[CardData] = []
		
		for s in trilho_vert.get_children():
			if "dados" in s and s.dados != null:
				lista_cartas.append(s.dados)
				
		hash_final[chave] = lista_cartas
		
	concluida.emit(hash_final)
