extends Control

@export var cena_carta: PackedScene      # arraste card.tscn no inspetor

@export var cena_inimigo: PackedScene    # arraste enemy.tscn

@export var cena_lista: PackedScene

@onready var _cartas: HBoxContainer = $Layout/DeckCard
@onready var _inimigos: HBoxContainer = $Layout/AreaInimigos

@onready var Vida


const TAM_MAO := 8

var _baralho: Array[CardData] = []

var _selecionadas: Array[CardData] = []


func _on_sort_suit_pressed() -> void:
	_sort_hand(func(a, b):
		if a.dados.naipe != b.dados.naipe:
			return a.dados.naipe < b.dados.naipe
		return a.dados.valor < b.dados.valor)

func _on_sort_value_pressed() -> void:
	_sort_hand(func(a, b):
		if a.dados.valor != b.dados.valor:
			return a.dados.valor < b.dados.valor
		return a.dados.naipe < b.dados.naipe)

func _sort_hand(compare: Callable) -> void:
	var cards := _cartas.get_children()
	cards.sort_custom(compare)
	for i in cards.size():
		_cartas.move_child(cards[i], i)


func _ready() -> void:
	_baralho = _criar_baralho()
	_baralho.shuffle()
	_comprar(TAM_MAO)

	for i in 3:
		var e = cena_inimigo.instantiate()
		_inimigos.add_child(e)
		e.configurar("Inimigo %d" % (i + 1), 100)

	$Layout/BotoesEstruturas/btnLista.pressed.connect(_ao_apertar_lista)
	$Layout/BotoesEstruturas/btnHash.pressed.connect(_ao_apertar_hash)
	$Layout/BotoesSort/SortSuitButton.pressed.connect(_on_sort_suit_pressed)
	$Layout/BotoesSort/SortValueButton.pressed.connect(_on_sort_value_pressed)

func _comprar(qtd: int) -> void:
	for i in qtd:
		if _baralho.is_empty():
			return
		var d: CardData = _baralho.pop_back()
		var c = cena_carta.instantiate()
		_cartas.add_child(c)
		c.configurar(d)
		c.alternada.connect(_ao_alternar_carta)
	_on_sort_suit_pressed()
	_on_sort_value_pressed()


func _criar_baralho() -> Array[CardData]:
	var b: Array[CardData] = []
	
	for naipe in CardData.Naipe.values():
		for valor in range(1, 14):
			var d := CardData.new()
			d.valor = valor 
			d.naipe = naipe
			b.append(d)
	return b


func _ao_alternar_carta(carta: Control, marcada: bool) -> void:
	if marcada:
		_selecionadas.append(carta.dados)
	else:
		_selecionadas.erase(carta.dados)

func _ao_apertar_lista() -> void:
	if _selecionadas.is_empty():
		return

	for c in _cartas.get_children():
		if c.dados in _selecionadas:
			c.visible = false                     # some completamente

	var view = cena_lista.instantiate()
	add_child(view)
	view.z_index = 10                             # garante ficar acima de tudo
	view._abrir(_selecionadas)
	var arranjo = await view.concluida
	view.queue_free()

	_aplicar_dano(ListaEncadeada.calcular(arranjo))

	for c in _cartas.get_children():
		if c.dados in arranjo:
			c.queue_free()                        # saem da mão de vez
	_selecionadas.clear()
	_comprar(arranjo.size())                      # entram cartas novas
	
func _ao_apertar_hash() -> void:
	if _selecionadas.is_empty():
		return

	for c in _cartas.get_children():
		if c.dados in _selecionadas:
			c.visible = false

	var view = preload("res://structure/hash/hash_view.tscn").instantiate()
	add_child(view)
	view.z_index = 10
	view._abrir(12, _selecionadas)
	var arranjo: Dictionary = await view.concluida
	view.queue_free()

	var usadas: Array[CardData] = []
	for chave in arranjo.keys():
		usadas.append_array(arranjo[chave])

	var resultado = HashCalc.calcular(arranjo)
	print("Hash calculada - Tamanho do grupo: ", resultado["dano_total"])

	if resultado["dano_total"]:
		_aplicar_dano(resultado["dano_total"])

	for c in _cartas.get_children():
		if c.dados in usadas:
			c.queue_free()
	_selecionadas.clear()
	_comprar(usadas.size())

func _aplicar_dano(valor: int) -> void:
	var alvos := _inimigos.get_children()
	if alvos.is_empty():
		return

	#for e in _inimigos.get_children():
		#e.receber_dano(valor)
	alvos[0].receber_dano(valor)
