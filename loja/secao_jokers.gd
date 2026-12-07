class_name SecaoJokers
extends SecaoLoja
## Ofertas de Jokers + reroll. Rerolls grátis vêm de Run.rerolls_gratis().

const QTD_OFERTAS := 3

var _ofertas: Array = []   # [{joker, comprado}]
var _rerolls_usados := 0
var _fileira_ofertas: HBoxContainer
var _btn_reroll: Button


func _ready() -> void:
	_titulo("Jokers")
	_fileira_ofertas = _fileira()
	_btn_reroll = Button.new()
	_btn_reroll.pressed.connect(_reroll)
	add_child(_btn_reroll)
	_sortear()


func _sortear() -> void:
	_ofertas.clear()
	for j in Run.sortear_jokers(QTD_OFERTAS):
		_ofertas.append({"joker": j, "comprado": false})


func atualizar() -> void:
	_limpar(_fileira_ofertas)
	var cheio := Run.slots.size() >= Run.MAX_SLOTS

	for o in _ofertas:
		var j: JokerData = o.joker
		var b: Button
		if o.comprado:
			b = _botao("Comprado", "", true)
		else:
			var preco := Run.preco_final(j.preco)
			var dica := _descricao(j)
			if cheio:
				dica = "Slots cheios: venda um Joker na aba Vender.\n" + dica
			b = _botao("%s\n%d$" % [_nome(j), preco], dica, cheio or Run.dinheiro < preco)
			b.pressed.connect(_comprar.bind(o))
		_fileira_ofertas.add_child(b)

	var custo := _custo_reroll()
	_btn_reroll.text = "Reroll (grátis)" if custo == 0 else "Reroll (%d$)" % custo
	_btn_reroll.disabled = Run.dinheiro < custo


func _custo_reroll() -> int:
	return 0 if _rerolls_usados < Run.rerolls_gratis() else Run.PRECO_REROLL


func _comprar(o: Dictionary) -> void:
	if o.comprado:
		return
	if Run.comprar_joker(o.joker):
		o.comprado = true
		mudou.emit()


func _reroll() -> void:
	if not Run.pagar(_custo_reroll()):
		return
	_rerolls_usados += 1
	_sortear()
	mudou.emit()
