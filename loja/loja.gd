extends Control

const CATALOGO: Array[Dictionary] = [
	{"id": "joker_modulo",  "nome": "Joker do Módulo", "desc": "Muda o módulo do hash",       "preco": 30},
	{"id": "joker_lacuna",  "nome": "Joker de Lacuna", "desc": "Bônus por lacunas na lista",  "preco": 40},
	{"id": "joker_espelho", "nome": "Joker Espelho",   "desc": "Espelha a árvore",            "preco": 50},
	{"id": "joker_circular","nome": "Lista Circular",  "desc": "Dobra os passos da lista",    "preco": 60},
]
const QTD_ITENS := 3

@onready var _itens: HBoxContainer = $Layout/Itens
@onready var _lbl_dinheiro: Label = $Layout/LabelDinheiro

func _ready() -> void:
	$Layout/Voltar.pressed.connect(Run.sair_da_loja)

	# só oferece o que o jogador ainda não tem
	var pool: Array = CATALOGO.filter(func(i: Dictionary) -> bool:
		return not Run.jokers.has(i["id"]))
	pool.shuffle()

	for item in pool.slice(0, QTD_ITENS):
		_criar_item(item)
	_atualizar_dinheiro()

func _criar_item(item: Dictionary) -> void:
	var box := VBoxContainer.new()
	var nome := Label.new()
	nome.text = item["nome"]
	var desc := Label.new()
	desc.text = item["desc"]
	var btn := Button.new()
	btn.text = "Comprar ($%d)" % item["preco"]
	btn.pressed.connect(_comprar.bind(item, btn))
	box.add_child(nome)
	box.add_child(desc)
	box.add_child(btn)
	_itens.add_child(box)

func _comprar(item: Dictionary, btn: Button) -> void:
	if Run.dinheiro < item["preco"]:
		return
	Run.dinheiro -= item["preco"]
	Run.jokers.append(item["id"])
	btn.disabled = true
	btn.text = "Comprado"
	_atualizar_dinheiro()

func _atualizar_dinheiro() -> void:
	_lbl_dinheiro.text = "$ %d" % Run.dinheiro
