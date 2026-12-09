class_name AbaVender
extends SecaoLoja
## Aba "Vender": lista os Jokers equipados (Run.slots) com o valor de venda.

const CENA_JOKER_PADRAO: PackedScene = preload("res://jokers/joker.tscn")
const JokerUIHelper = preload("res://jokers/joker_ui.gd")

const COR_FUNDO_VENDA := Color(0.10, 0.11, 0.14, 0.92)
const COR_VENDA := Color("2ecc71")          # Verde para ganho em dinheiro ao vender
const COR_VENDA_HOVER := Color("27ae60")
const COR_VAZIO := Color(0.60, 0.63, 0.68)

@export var cena_joker: PackedScene = CENA_JOKER_PADRAO

var _lbl_titulo: Label
var _fileira_slots: HBoxContainer
var _vazio: Label


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_garantir_estrutura()


func _garantir_estrutura() -> void:
	if cena_joker == null:
		cena_joker = CENA_JOKER_PADRAO

	# Título sempre criado antes da fileira para manter a ordem vertical correta
	if _lbl_titulo == null:
		_lbl_titulo = _titulo("SEUS JOKERS")

	if _fileira_slots == null:
		_fileira_slots = _fileira()
		_fileira_slots.alignment = BoxContainer.ALIGNMENT_CENTER
		_fileira_slots.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_fileira_slots.add_theme_constant_override("separation", 20)

	if _vazio == null:
		_vazio = Label.new()
		_vazio.text = "Nenhum Joker equipado."
		_vazio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_vazio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_vazio.add_theme_font_size_override("font_size", 14)
		_vazio.add_theme_color_override("font_color", COR_VAZIO)
		add_child(_vazio)


func atualizar() -> void:
	_garantir_estrutura()
	_lbl_titulo.text = "SEUS JOKERS (%d/%d)" % [Run.slots.size(), Run.MAX_SLOTS]
	_limpar(_fileira_slots)
	_vazio.visible = Run.slots.is_empty()

	for j in Run.slots:
		if not (j is JokerData):
			continue

		var joker_data: JokerData = j as JokerData
		var card := VBoxContainer.new()
		card.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_theme_constant_override("separation", 8)

		var margem := MarginContainer.new()
		margem.add_theme_constant_override("margin_top", 20) # folga para hover/animação do slot
		card.add_child(margem)

		var slot := JokerUIHelper.criar_slot(joker_data, cena_joker, JokerUIHelper.TAM_LOJA)
		margem.add_child(slot)

		var valor := Run.valor_venda(joker_data)
		var dica := _descricao(joker_data)
		var painel_venda := _criar_painel_venda(joker_data, valor, dica)
		card.add_child(painel_venda)

		_fileira_slots.add_child(card)


func _criar_painel_venda(joker_data: JokerData, valor: int, dica: String) -> PanelContainer:
	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(JokerUIHelper.TAM_LOJA.x * 0.95, 34)
	painel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	painel.tooltip_text = dica

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = COR_FUNDO_VENDA
	estilo.border_color = COR_VENDA
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(6)
	painel.add_theme_stylebox_override("panel", estilo)

	var btn := Button.new()
	btn.text = "Vender (+%d$)" % valor
	btn.tooltip_text = "%s\n%s" % [_nome(joker_data), dica]
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_estilizar_botao_venda(btn)
	btn.pressed.connect(_vender.bind(joker_data))
	painel.add_child(btn)

	return painel


func _estilizar_botao_venda(btn: Button) -> void:
	var transparente := StyleBoxFlat.new()
	transparente.bg_color = Color(0, 0, 0, 0)

	var hover := StyleBoxFlat.new()
	hover.bg_color = COR_VENDA * Color(1, 1, 1, 0.16)
	hover.set_corner_radius_all(6)

	var pressed := StyleBoxFlat.new()
	pressed.bg_color = COR_VENDA_HOVER * Color(1, 1, 1, 0.25)
	pressed.set_corner_radius_all(6)

	btn.add_theme_stylebox_override("normal", transparente)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", COR_VENDA)


func _vender(j: JokerData) -> void:
	Run.vender(j)
	mudou.emit()
