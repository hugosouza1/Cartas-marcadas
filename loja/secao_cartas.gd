class_name SecaoCartas
extends SecaoLoja
## Ofertas de cartas avulsas usando a cena real da carta.
## Clicar na carta compra. A carta comprada vai para Run.cartas_extras.

const CARTA_CENA := preload("res://cards/card.tscn")   # AJUSTE o caminho da cena da carta
const TAM_CARTA := Vector2(90, 130)                    # AJUSTE ao tamanho real da sua carta
const QTD_OFERTAS := 3
const VALOR_MIN := 1
const VALOR_MAX := 13

var _ofertas: Array = []   # [{dados: CardData, comprada: bool}]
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
		var d := CardData.new()
		d.naipe = CardData.Naipe.values().pick_random()
		d.valor = randi_range(VALOR_MIN, VALOR_MAX)
		_ofertas.append({"dados": d, "comprada": false})


func atualizar() -> void:
	_limpar(_fileira_ofertas)
	var preco := Run.preco_final(Run.PRECO_CARTA)
	for o in _ofertas:
		_montar_oferta(o, preco)

	_btn_reroll.text = "Reroll (%d$)" % Run.PRECO_REROLL
	_btn_reroll.disabled = Run.dinheiro < Run.PRECO_REROLL


func _montar_oferta(o: Dictionary, preco: int) -> void:
	# A coluna precisa estar na árvore ANTES de instanciar a carta,
	# porque card.gd usa @onready e configurar() depende disso.
	var col := VBoxContainer.new()
	_fileira_ofertas.add_child(col)

	var margem := MarginContainer.new()
	margem.add_theme_constant_override("margin_top", 28)   # espaço para a carta subir no hover
	col.add_child(margem)

	var carta: Control = CARTA_CENA.instantiate()
	carta.custom_minimum_size = TAM_CARTA
	margem.add_child(carta)
	carta.configurar(o.dados)

	var lbl := Label.new()
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(lbl)

	if o.comprada:
		carta.definir_habilitada(false)
		lbl.text = "Comprada"
	else:
		carta.definir_habilitada(Run.dinheiro >= preco)
		lbl.text = "%d$" % preco
		carta.alternada.connect(_ao_clicar.bind(o))


# alternada(carta, selecionada) + o bind(o) no fim
func _ao_clicar(carta: Control, _selecionada: bool, o: Dictionary) -> void:
	carta.desmarcar()   # na loja a carta não fica "selecionada"
	if o.comprada:
		return
	if Run.comprar_carta(o.dados.naipe, o.dados.valor):
		o.comprada = true
		mudou.emit()


func _reroll() -> void:
	if not Run.pagar(Run.PRECO_REROLL):
		return
	_sortear()
	mudou.emit()
