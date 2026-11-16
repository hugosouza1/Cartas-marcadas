extends Control

const QTD_ITENS := 3
const CUSTO_REROLL := 10

@onready var _layout: VBoxContainer = $Layout
@onready var _titulo: Label = $Layout/Titulo
@onready var _itens: HBoxContainer = $Layout/Itens
@onready var _lbl_dinheiro: Label = $Layout/LabelDinheiro
@onready var _btn_voltar: Button = $Layout/Voltar

var _btn_reroll: Button
var _rerolls_usados := 0
var _ofertas: Array = []   # [{"joker": JokerData, "btn": Button, "comprado": bool}]

func _ready() -> void:
	if Run.dinheiro == 0:
		Run.dinheiro = 100

	_layout.add_theme_constant_override("separation", 22)
	_itens.add_theme_constant_override("separation", 24)
	_itens.alignment = BoxContainer.ALIGNMENT_CENTER

	_estilizar_cabecalho()

	# Cria uma linha inferior para os botões Reroll e Voltar ficarem lado a lado
	var barra_acoes := HBoxContainer.new()
	barra_acoes.alignment = BoxContainer.ALIGNMENT_CENTER
	barra_acoes.add_theme_constant_override("separation", 18)
	_layout.add_child(barra_acoes)

	_btn_reroll = Button.new()
	_btn_reroll.custom_minimum_size = Vector2(180, 44)
	_btn_reroll.pressed.connect(_rerolar)
	_estilizar_botao(_btn_reroll, Color(0.18, 0.45, 0.78, 0.95), Color(0.4, 0.9, 1.0, 1.0))
	barra_acoes.add_child(_btn_reroll)

	_btn_voltar.reparent(barra_acoes)
	_btn_voltar.text = "Voltar ao Mapa"
	_btn_voltar.custom_minimum_size = Vector2(180, 44)
	_btn_voltar.pressed.connect(Run.sair_da_loja)
	_estilizar_botao(_btn_voltar, Color(0.16, 0.20, 0.28, 0.92), Color(0.55, 0.65, 0.80, 0.8))

	_sortear()
	_atualizar()

func _estilizar_cabecalho() -> void:
	_titulo.text = "LOJA DE CORINGAS"
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.add_theme_font_size_override("font_size", 28)
	_titulo.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))

	_lbl_dinheiro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_dinheiro.add_theme_font_size_override("font_size", 18)
	_lbl_dinheiro.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))

	var painel_hud := StyleBoxFlat.new()
	painel_hud.bg_color = Color(0.11, 0.14, 0.22, 0.95)
	painel_hud.border_color = Color(0.85, 0.70, 0.30, 0.85)
	painel_hud.set_border_width_all(2)
	painel_hud.set_corner_radius_all(8)
	painel_hud.content_margin_left = 18
	painel_hud.content_margin_right = 18
	painel_hud.content_margin_top = 8
	painel_hud.content_margin_bottom = 8
	_lbl_dinheiro.add_theme_stylebox_override("normal", painel_hud)

func _sortear() -> void:
	for f in _itens.get_children():
		_itens.remove_child(f)
		f.queue_free()
	_ofertas.clear()

	var pool: Array = JokersDB.todos().filter(func(j: JokerData) -> bool:
		return not Run.slots.any(func(s: JokerData) -> bool: return s.id == j.id))
	pool.shuffle()

	for j in pool.slice(0, QTD_ITENS):
		_criar_item(j)

func _criar_item(j: JokerData) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(220, 310)

	var estilo_card := StyleBoxFlat.new()
	estilo_card.bg_color = Color(0.11, 0.15, 0.23, 0.96)
	estilo_card.border_color = Color(0.85, 0.70, 0.30, 0.85)
	estilo_card.set_border_width_all(2)
	estilo_card.set_corner_radius_all(12)
	estilo_card.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	estilo_card.shadow_size = 8
	estilo_card.content_margin_left = 16
	estilo_card.content_margin_right = 16
	estilo_card.content_margin_top = 16
	estilo_card.content_margin_bottom = 16
	card.add_theme_stylebox_override("panel", estilo_card)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)

	if j.arte:
		var img := TextureRect.new()
		img.texture = j.arte
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.custom_minimum_size = Vector2(120, 120)
		box.add_child(img)

	var nome := Label.new()
	nome.text = j.nome
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nome.add_theme_font_size_override("font_size", 17)
	nome.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	box.add_child(nome)

	var sep := HSeparator.new()
	sep.modulate = Color(1.0, 1.0, 1.0, 0.25)
	box.add_child(sep)

	var desc := Label.new()
	desc.text = j.desc
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc.add_theme_font_size_override("font_size", 14)
	desc.add_theme_color_override("font_color", Color(0.86, 0.90, 0.96))
	box.add_child(desc)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 40)
	_estilizar_botao(btn, Color(0.16, 0.55, 0.34, 0.95), Color(0.35, 0.88, 0.58, 1.0))
	var oferta := {"joker": j, "btn": btn, "comprado": false}
	btn.pressed.connect(_comprar.bind(oferta))
	box.add_child(btn)

	_itens.add_child(card)
	_ofertas.append(oferta)

func _estilizar_botao(btn: Button, cor_fundo: Color, cor_borda: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = cor_fundo
	normal.border_color = cor_borda
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(8)

	var hover := normal.duplicate()
	hover.bg_color = cor_fundo.lightened(0.15)
	hover.border_color = Color.WHITE

	var disabled := normal.duplicate()
	disabled.bg_color = Color(0.16, 0.18, 0.22, 0.7)
	disabled.border_color = Color(0.35, 0.38, 0.45, 0.5)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", normal)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color(0.6, 0.65, 0.72))

func _comprar(oferta: Dictionary) -> void:
	var j: JokerData = oferta["joker"]
	var preco := Run.preco_final(j.preco)
	if Run.dinheiro < preco:
		return
	if not Run.equipar(j):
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
	_lbl_dinheiro.text = "  $ %d   |   Coringas: %d/%d  " % [Run.dinheiro, Run.slots.size(), Run.MAX_SLOTS]
	var cheio := Run.slots.size() >= Run.MAX_SLOTS

	for o in _ofertas:
		var btn: Button = o["btn"]
		var preco := Run.preco_final(o["joker"].preco)
		if o["comprado"]:
			btn.text = "Comprado ✓"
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
