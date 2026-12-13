class_name SecaoJokers
extends SecaoLoja
## Ofertas de Jokers + reroll. Rerolls grátis vêm de Run.rerolls_gratis().

const QTD_OFERTAS := 3
const TAM_JOKER := Vector2(140, 196) # proporção 5:7

const CENA_JOKER_PADRAO: PackedScene = preload("res://jokers/joker.tscn")
const JokerUIHelper = preload("res://jokers/joker_ui.gd")
@export var cena_joker: PackedScene = CENA_JOKER_PADRAO

const COR_FUNDO_STATUS := Color(0.10, 0.11, 0.14, 0.92)
const COR_PRECO_OK := Color("f1c40f")
const COR_PRECO_CARO := Color("e74c3c")
const COR_COMPRADO := Color(0.55, 0.60, 0.65)
const COR_REROLL_BORDA := Color("3498db")
const COR_REROLL_GRATIS := Color("2ecc71")

var _ofertas: Array = []   # [{joker, comprado}]
var _rerolls_usados := 0
var _fileira_ofertas: HBoxContainer
var _btn_reroll: Button


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if cena_joker == null:
		cena_joker = CENA_JOKER_PADRAO

	_titulo("JOKERS")
	_garantir_estrutura()

	_fileira_ofertas.alignment = BoxContainer.ALIGNMENT_CENTER
	_fileira_ofertas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fileira_ofertas.add_theme_constant_override("separation", 20)

	add_spacer(false)

	var linha_reroll := HBoxContainer.new()
	linha_reroll.alignment = BoxContainer.ALIGNMENT_CENTER
	linha_reroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(linha_reroll)

	_btn_reroll = Button.new()
	_btn_reroll.custom_minimum_size = Vector2(165, 36)
	_btn_reroll.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_btn_reroll.pressed.connect(_reroll)
	linha_reroll.add_child(_btn_reroll)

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
		var card := VBoxContainer.new()
		card.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_theme_constant_override("separation", 8)

		var margem := MarginContainer.new()
		margem.add_theme_constant_override("margin_top", 20) # folga para hover/animação do slot
		card.add_child(margem)

		var slot := JokerUIHelper.criar_slot(j, cena_joker, JokerUIHelper.TAM_LOJA)
		margem.add_child(slot)

		var preco := Run.preco_final(j.preco)
		var dica := _descricao(j)
		if cheio and not o.comprado:
			dica = "Slots cheios: venda um Joker na aba Vender.\n" + dica

		var painel_acao := _criar_painel_compra(o.comprado, preco, cheio, dica)
		card.add_child(painel_acao)

		if not o.comprado:
			var pode_comprar := not cheio and Run.dinheiro >= preco
			var btn_acao := Button.new()
			btn_acao.text = "Comprar (%d$)" % preco
			btn_acao.tooltip_text = dica
			btn_acao.disabled = not pode_comprar
			btn_acao.mouse_default_cursor_shape = Control.CURSOR_ARROW if not pode_comprar else Control.CURSOR_POINTING_HAND
			btn_acao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn_acao.size_flags_vertical = Control.SIZE_EXPAND_FILL
			_estilizar_botao_compra(btn_acao, pode_comprar)
			btn_acao.pressed.connect(_comprar.bind(o))
			painel_acao.add_child(btn_acao)
		else:
			slot.modulate = Color(0.75, 0.75, 0.78, 0.85)
			var lbl_comprado := Label.new()
			lbl_comprado.text = "COMPRADO"
			lbl_comprado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl_comprado.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			lbl_comprado.add_theme_font_size_override("font_size", 13)
			lbl_comprado.add_theme_color_override("font_color", COR_COMPRADO)
			painel_acao.add_child(lbl_comprado)

		_fileira_ofertas.add_child(card)

	var custo := _custo_reroll()
	var pode_reroll := Run.dinheiro >= custo
	_btn_reroll.text = "🎲 Reroll (grátis)" if custo == 0 else "🎲 Reroll (%d$)" % custo
	_btn_reroll.disabled = not pode_reroll
	_btn_reroll.mouse_default_cursor_shape = Control.CURSOR_ARROW if not pode_reroll else Control.CURSOR_POINTING_HAND
	_estilizar_botao_reroll(custo == 0, pode_reroll)


func _criar_painel_compra(comprado: bool, preco: int, cheio: bool, dica: String) -> PanelContainer:
	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(JokerUIHelper.TAM_LOJA.x * 0.9, 30)
	painel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	painel.tooltip_text = dica

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = COR_FUNDO_STATUS
	estilo.set_corner_radius_all(6)
	estilo.set_border_width_all(1)

	if comprado:
		estilo.border_color = COR_COMPRADO
	elif cheio or Run.dinheiro < preco:
		estilo.border_color = COR_PRECO_CARO
	else:
		estilo.border_color = COR_PRECO_OK

	painel.add_theme_stylebox_override("panel", estilo)
	return painel


func _estilizar_botao_compra(btn: Button, pode_comprar: bool) -> void:
	var transparente := StyleBoxFlat.new()
	transparente.bg_color = Color(0, 0, 0, 0)

	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(1, 1, 1, 0.08)
	hover.set_corner_radius_all(6)

	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color(1, 1, 1, 0.14)
	pressed.set_corner_radius_all(6)

	btn.add_theme_stylebox_override("normal", transparente)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", transparente)
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", COR_PRECO_OK if pode_comprar else COR_PRECO_CARO)
	btn.add_theme_color_override("font_disabled_color", COR_PRECO_CARO)


func _estilizar_botao_reroll(eh_gratis: bool, pode_reroll: bool) -> void:
	var cor_borda := COR_REROLL_GRATIS if eh_gratis else COR_REROLL_BORDA

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.14, 0.16, 0.21, 0.95)
	normal.border_color = cor_borda
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(8)

	var hover := normal.duplicate()
	hover.bg_color = Color(0.20, 0.24, 0.32, 1.0)
	hover.border_color = cor_borda.lightened(0.2)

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
	_btn_reroll.add_theme_color_override("font_color", COR_REROLL_GRATIS if eh_gratis else Color.WHITE)
	_btn_reroll.add_theme_color_override("font_disabled_color", Color(0.5, 0.5, 0.55))


func _garantir_estrutura() -> void:
	if cena_joker == null:
		cena_joker = CENA_JOKER_PADRAO
	if _fileira_ofertas == null:
		_fileira_ofertas = _fileira()


func _custo_reroll() -> int:
	return 0 if _rerolls_usados < Run.rerolls_gratis() else Run.preco_reroll_atual()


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
	Run.registrar_reroll()
	_sortear()
	mudou.emit()
