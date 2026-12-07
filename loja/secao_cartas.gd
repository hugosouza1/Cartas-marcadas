class_name SecaoCartas
extends SecaoLoja
## Ofertas de cartas avulsas que entram no baralho (Run.cartas_extras).

const QTD_OFERTAS := 3
const NOMES_NAIPE := ["Fogo", "Gelo", "Raio", "Vento"]   # confira a ordem do seu enum de naipe
const VALOR_MIN := 1
const VALOR_MAX := 13                                      # ajuste ao seu baralho

var _ofertas: Array = []   # [{naipe, valor, comprada}]
var _fileira_ofertas: HBoxContainer

var _btn_reroll: Button

func _ready() -> void:
	_titulo("Cartas")
	_fileira_ofertas = _fileira()
	_btn_reroll = Button.new()
	_btn_reroll.pressed.connect(_reroll)
	add_child(_btn_reroll)
	_sortear()


func _sortear() -> void:
	_ofertas.clear()
	for i in QTD_OFERTAS:
		_ofertas.append({
			"naipe": randi() % NOMES_NAIPE.size(),
			"valor": randi_range(VALOR_MIN, VALOR_MAX),
			"comprada": false,
		})


func atualizar() -> void:
	_limpar(_fileira_ofertas)
	var preco := Run.preco_final(Run.PRECO_CARTA)
	for o in _ofertas:
		var b: Button
		if o.comprada:
			b = _botao("Comprada", "", true)
		else:
			var texto := "%s %d\n%d$" % [NOMES_NAIPE[o.naipe], o.valor, preco]
			b = _botao(texto, "", Run.dinheiro < preco)
			b.pressed.connect(_comprar.bind(o))
		_fileira_ofertas.add_child(b)
		
	_btn_reroll.text = "Reroll (%d$)" % Run.PRECO_REROLL
	_btn_reroll.disabled = Run.dinheiro < Run.PRECO_REROLL


func _comprar(o: Dictionary) -> void:
	if o.comprada:
		return
	if Run.comprar_carta(o.naipe, o.valor):
		o.comprada = true
		mudou.emit()
		
		
func _reroll() -> void:
	if not Run.pagar(Run.PRECO_REROLL):
		return
	_sortear()
	mudou.emit()
