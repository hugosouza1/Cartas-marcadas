extends Control

const QTD_ITENS := 3
const CUSTO_REROLL := 10   # chute meu, ajuste

@onready var _itens: HBoxContainer = $Layout/Itens
@onready var _lbl_dinheiro: Label = $Layout/LabelDinheiro

var _btn_reroll: Button
var _rerolls_usados := 0
var _ofertas: Array = []   # [{"joker": JokerData, "btn": Button, "comprado": bool}]

func _ready() -> void:
	
	if Run.dinheiro == 0:
		Run.dinheiro = 100
		
	$Layout/Voltar.pressed.connect(Run.sair_da_loja)

	_btn_reroll = Button.new()
	_btn_reroll.pressed.connect(_rerolar)
	$Layout.add_child(_btn_reroll)

	_sortear()
	_atualizar()

func _sortear() -> void:
	for f in _itens.get_children():
		_itens.remove_child(f)
		f.queue_free()
	_ofertas.clear()

	# só oferece o que o jogador ainda não tem equipado
	var pool: Array = JokersDB.todos().filter(func(j: JokerData) -> bool:
		return not Run.slots.any(func(s: JokerData) -> bool: return s.id == j.id))
	pool.shuffle()

	for j in pool.slice(0, QTD_ITENS):
		_criar_item(j)

func _criar_item(j: JokerData) -> void:
	var box := VBoxContainer.new()

	if j.arte:
		var img := TextureRect.new()
		img.texture = j.arte
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.custom_minimum_size = Vector2(160, 220)
		box.add_child(img)

	var nome := Label.new()
	nome.text = j.nome
	box.add_child(nome)

	var desc := Label.new()
	desc.text = j.desc
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size.x = 160
	box.add_child(desc)

	var btn := Button.new()
	var oferta := {"joker": j, "btn": btn, "comprado": false}
	btn.pressed.connect(_comprar.bind(oferta))
	box.add_child(btn)

	_itens.add_child(box)
	_ofertas.append(oferta)

func _comprar(oferta: Dictionary) -> void:
	var j: JokerData = oferta["joker"]
	var preco := Run.preco_final(j.preco)
	if Run.dinheiro < preco:
		return
	if not Run.equipar(j):   # slots cheios: não cobra
		return
	Run.dinheiro -= preco
	oferta["comprado"] = true
	_atualizar()

func _rerolar() -> void:
	var gratis := maxi(0, Run.rerolls_gratis() - _rerolls_usados)
	if gratis > 0:
		_rerolls_usados += 1
	else:
		var custo := Run.preco_final(CUSTO_REROLL)
		if Run.dinheiro < custo:
			return
		Run.dinheiro -= custo
	_sortear()
	_atualizar()

func _atualizar() -> void:
	_lbl_dinheiro.text = "$ %d" % Run.dinheiro
	var cheio := Run.slots.size() >= Run.MAX_SLOTS

	for o in _ofertas:
		var btn: Button = o["btn"]
		var preco := Run.preco_final(o["joker"].preco)
		if o["comprado"]:
			btn.text = "Comprado"
			btn.disabled = true
		elif cheio:
			btn.text = "Slots cheios"
			btn.disabled = true
		else:
			btn.text = "Comprar ($%d)" % preco
			btn.disabled = Run.dinheiro < preco

	var gratis := maxi(0, Run.rerolls_gratis() - _rerolls_usados)
	var custo := Run.preco_final(CUSTO_REROLL)
	_btn_reroll.text = "Reroll (grátis)" if gratis > 0 else "Reroll ($%d)" % custo
	_btn_reroll.disabled = gratis == 0 and Run.dinheiro < custo
