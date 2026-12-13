class_name SecaoCartas
extends SecaoLoja
## Ofertas de cartas avulsas usando a cena real da carta.
## Clicar na carta compra. A carta comprada vai para Run.cartas_extras.

const CARTA_CENA := preload("res://cards/card.tscn")   # AJUSTE o caminho da cena da carta
const TAM_CARTA := Vector2(90, 130)                    # AJUSTE ao tamanho real da sua carta
const QTD_OFERTAS := 3
const VALOR_MIN := 1
const VALOR_MAX := 13

const COR_FUNDO_ETIQUETA := Color(0.10, 0.11, 0.14, 0.92)
const COR_BORDA_ETIQUETA := Color(0.28, 0.30, 0.36, 1.0)
const COR_PRECO_OK := Color("f1c40f")
const COR_PRECO_CARO := Color("e74c3c")
const COR_COMPRADA := Color(0.55, 0.60, 0.65)
const COR_REROLL_BORDA := Color("3498db")

var _ofertas: Array = []   # [{dados: CardData, comprada: bool}]
var _fileira_ofertas: HBoxContainer
var _btn_reroll: Button


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

	_titulo("CARTAS")

	_fileira_ofertas = _fileira()
	_fileira_ofertas.alignment = BoxContainer.ALIGNMENT_CENTER
	_fileira_ofertas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fileira_ofertas.add_theme_constant_override("separation", 20)

	add_spacer(false)

	var linha_reroll := HBoxContainer.new()
	linha_reroll.alignment = BoxContainer.ALIGNMENT_CENTER
	linha_reroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(linha_reroll)

	_btn_reroll = Button.new()
	_btn_reroll.custom_minimum_size = Vector2(150, 36)
	_btn_reroll.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_estilizar_botao_reroll()
	_btn_reroll.pressed.connect(_reroll)
	linha_reroll.add_child(_btn_reroll)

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

	var custo_reroll := Run.preco_reroll_atual()
	var pode_reroll := Run.dinheiro >= custo_reroll
	_btn_reroll.text = "🎲 Reroll (%d$)" % custo_reroll
	_btn_reroll.disabled = not pode_reroll
	_btn_reroll.mouse_default_cursor_shape = Control.CURSOR_ARROW if not pode_reroll else Control.CURSOR_POINTING_HAND
	_btn_reroll.add_theme_color_override("font_color", Color.WHITE if pode_reroll else Color(0.5, 0.5, 0.55))


func _montar_oferta(o: Dictionary, preco: int) -> void:
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 8)
	_fileira_ofertas.add_child(col)

	# A coluna precisa estar na árvore ANTES de instanciar a carta,
	# porque card.gd usa @onready e configurar() depende disso.
	var margem := MarginContainer.new()
	margem.add_theme_constant_override("margin_top", 28)   # espaço para a carta subir no hover
	col.add_child(margem)

	var carta: Control = CARTA_CENA.instantiate()
	carta.custom_minimum_size = TAM_CARTA
	margem.add_child(carta)
	carta.configurar(o.dados)

	var etiqueta := _criar_etiqueta_status(o, preco)
	col.add_child(etiqueta)

	if o.comprada:
		carta.definir_habilitada(false)
		carta.modulate = Color(0.75, 0.75, 0.78, 0.85)
	else:
		carta.definir_habilitada(Run.dinheiro >= preco)
		carta.modulate = Color.WHITE
		carta.alternada.connect(_ao_clicar.bind(o))


func _criar_etiqueta_status(o: Dictionary, preco: int) -> PanelContainer:
	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(TAM_CARTA.x * 0.85, 24)
	painel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = COR_FUNDO_ETIQUETA
	estilo.set_corner_radius_all(6)
	estilo.set_border_width_all(1)

	var lbl := Label.new()
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 13)

	if o.comprada:
		estilo.border_color = COR_COMPRADA
		lbl.text = "COMPRADA"
		lbl.add_theme_color_override("font_color", COR_COMPRADA)
	else:
		var pode_comprar := Run.dinheiro >= preco
		estilo.border_color = COR_PRECO_OK if pode_comprar else COR_PRECO_CARO
		lbl.text = "%d$" % preco
		lbl.add_theme_color_override("font_color", COR_PRECO_OK if pode_comprar else COR_PRECO_CARO)

	painel.add_theme_stylebox_override("panel", estilo)
	painel.add_child(lbl)
	return painel


func _estilizar_botao_reroll() -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.14, 0.16, 0.21, 0.95)
	normal.border_color = COR_REROLL_BORDA
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(8)

	var hover := normal.duplicate()
	hover.bg_color = Color(0.20, 0.24, 0.32, 1.0)
	hover.border_color = COR_REROLL_BORDA.lightened(0.2)

	var pressed := normal.duplicate()
	pressed.bg_color = Color(0.10, 0.12, 0.16, 1.0)

	var disabled := StyleBoxFlat.new()
	disabled.bg_color = Color(0.11, 0.11, 0.13, 0.55)
	disabled.border_color = Color(0.28, 0.28, 0.32, 0.6)
	disabled.set_border_width_all(1)
	disabled.set_corner_radius_all(8)

	_btn_reroll.add_theme_stylebox_override("normal", normal)
	_btn_reroll.add_theme_stylebox_override("hover", hover)
	_btn_reroll.add_theme_stylebox_override("pressed", pressed)
	_btn_reroll.add_theme_stylebox_override("disabled", disabled)
	_btn_reroll.add_theme_font_size_override("font_size", 14)


# alternada(carta, selecionada) + o bind(o) no fim
func _ao_clicar(carta: Control, _selecionada: bool, o: Dictionary) -> void:
	carta.desmarcar()   # na loja a carta não fica "selecionada"
	if o.comprada:
		return
	if Run.comprar_carta(o.dados.naipe, o.dados.valor):
		o.comprada = true
		mudou.emit()


func _reroll() -> void:
	var custo := Run.preco_reroll_atual()
	if not Run.pagar(custo):
		return
	Run.registrar_reroll()
	_sortear()
	mudou.emit()
