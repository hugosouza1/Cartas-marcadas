extends Control

@export var cena_carta: PackedScene
@export var cena_inimigo: PackedScene
@export var cena_lista: PackedScene

@onready var _cartas: HBoxContainer = $Layout/DeckCard
@onready var _inimigos: HBoxContainer = $Layout/Arena/AreaInimigos

@onready var Vida

var _venceu := false

@onready var _area_jogador: HBoxContainer = $Layout/Arena/Heroi
@export var textura_jogador: Texture2D
var _jogador


@export var textura_vitoria: Texture2D
@export var textura_derrota: Texture2D
@onready var _tela_fim: Control = $TelaFim
@onready var _imagem_fim: TextureRect = $TelaFim/Imagem

var _terminou := false

const TAM_MAO := 8
var _baralho: Array[CardData] = []
var _selecionadas: Array[CardData] = []


func _ready() -> void:
	var p: Dictionary = Run.params_batalha
	if p.is_empty():  # permite rodar a batalha direto com F6
		p = {"vida_inimigo": 30, "inimigos": 1, "recompensa": 10}

	_baralho = _criar_baralho()
	_baralho.shuffle()
	_comprar(TAM_MAO)

	_jogador = cena_inimigo.instantiate()
	_area_jogador.add_child(_jogador)
	_jogador.configurar("Jogador", 50, textura_jogador)
	_jogador.morreu.connect(_ao_jogador_morrer)

	$TelaFim/BtnReiniciar.pressed.connect(_ao_apertar_fim)

	for i in range(p["inimigos"]):
		var e = cena_inimigo.instantiate()
		_inimigos.add_child(e)
		e.configurar("Inimigo %d" % (i + 1), p["vida_inimigo"])
		e.morreu.connect(_ao_inimigo_morrer.bind(e))

	$Layout/BotoesEstruturas/btnLista.pressed.connect(_ao_apertar_lista)
	$Layout/BotoesEstruturas/btnHash.pressed.connect(_ao_apertar_hash)
	$Layout/BotoesSort/SortSuitButton.pressed.connect(_on_sort_suit_pressed)
	$Layout/BotoesSort/SortValueButton.pressed.connect(_on_sort_value_pressed)

func _ao_inimigo_morrer(e: Node) -> void:
	_inimigos.remove_child(e)
	e.queue_free()
	if _inimigos.get_child_count() == 0:
		_mostrar_fim(textura_vitoria, true)

func _ao_jogador_morrer() -> void:
	_mostrar_fim(textura_derrota, false)


func _mostrar_fim(textura: Texture2D, venceu: bool) -> void:
	if _terminou:
		return
	_terminou = true
	_venceu = venceu
	_imagem_fim.texture = textura
	$TelaFim/BtnReiniciar.text = "Continuar" if venceu else "Voltar ao início"
	_tela_fim.visible = true

func _ao_apertar_fim() -> void:
	Run.fim_batalha(_venceu)





func _turno_inimigos() -> void:
	if _terminou:
		return
	for e in _inimigos.get_children():
		_jogador.receber_dano(e.ataque)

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
	if _terminou or _selecionadas.is_empty():
		return
		
	if _selecionadas.is_empty():
		return

	for c in _cartas.get_children():
		if c.dados in _selecionadas:
			c.visible = false                    

	var view = cena_lista.instantiate()
	add_child(view)
	view.z_index = 10
	view._abrir(_selecionadas)
	var arranjo = await view.concluida
	view.queue_free()

	_aplicar_dano(ListaEncadeada.calcular(arranjo))

	for c in _cartas.get_children():
		if c.dados in arranjo:
			c.queue_free()                        
	_selecionadas.clear()
	_comprar(arranjo.size())            
	_turno_inimigos()          
	
func _ao_apertar_hash() -> void:
	if _terminou or _selecionadas.is_empty():
		return
		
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
	_turno_inimigos()

func _aplicar_dano(valor: int) -> void:
	var alvos := _inimigos.get_children()
	if alvos.is_empty():
		return

	for e in _inimigos.get_children():
		e.receber_dano(valor)
	#alvos[0].receber_dano(valor)
