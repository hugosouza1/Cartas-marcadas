extends Control

const QTD_ITENS := 3
const CUSTO_REROLL := 10

@onready var _layout: VBoxContainer = $Layout
@onready var _titulo: Label = $Layout/Titulo
@onready var _itens: HBoxContainer = $Layout/Itens
@onready var _lbl_dinheiro: Label = $Layout/LabelDinheiro
@onready var _btn_voltar: Button = $Layout/Voltar

const CUSTO_CARTA := 15

const CUSTO_CURA := 25
const CUSTO_FORCA := 45
const CUSTO_VIDA := 40

var _melhorias_box: HBoxContainer
var _botoes_melhorias: Dictionary = {}

var _meus: HBoxContainer
var _cartas_box: HBoxContainer
var _ofertas_carta: Array = []   # [{"naipe": int, "valor": int, "btn": Button}]

var _btn_reroll: Button
var _rerolls_usados := 0
var _ofertas: Array = []   # [{"joker": JokerData, "btn": Button, "comprado": bool}]

func _ready() -> void:
	if Run.dinheiro == 0:
		Run.dinheiro = 100

	_layout.add_theme_constant_override("separation", 14)
	_itens.add_theme_constant_override("separation", 24)
	_itens.alignment = BoxContainer.ALIGNMENT_CENTER

	_estilizar_cabecalho()

	var lbl_meus := _rotulo_secao("SEUS CORINGAS (venda por 50%)")
	_layout.add_child(lbl_meus)
	_meus = HBoxContainer.new()
	_meus.alignment = BoxContainer.ALIGNMENT_CENTER
	_meus.add_theme_constant_override("separation", 12)
	_layout.add_child(_meus)

	var lbl_loja := _rotulo_secao("LOJA")
	_layout.add_child(lbl_loja)

	var lbl_cartas := _rotulo_secao("CARTAS (monte sua build)")
	_layout.add_child(lbl_cartas)
	_cartas_box = HBoxContainer.new()
	_cartas_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_cartas_box.add_theme_constant_override("separation", 12)
	_layout.add_child(_cartas_box)
	
	var lbl_melhorias := _rotulo_secao("MELHORIAS PERMANENTES")

	_melhorias_box = HBoxContainer.new()
	_melhorias_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_melhorias_box.add_theme_constant_override("separation", 16)

	_layout.add_child(lbl_melhorias)
	_layout.add_child(_melhorias_box)

	_criar_melhoria("cura", "Poção de Cura", "Recupera 30% da vida máxima", CUSTO_CURA)
	_criar_melhoria("forca", "Força Aprimorada", "+15% de dano permanente", CUSTO_FORCA)
	_criar_melhoria("vida", "Vitalidade", "+20% de vida máxima", CUSTO_VIDA)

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

	# ordem vertical: título, dinheiro, meus jokers, loja, cartas, ações
	var ordem: Array[Control] = [
		_titulo,
		_lbl_dinheiro,
		lbl_meus,
		_meus,
		lbl_loja,
		_itens,
		lbl_cartas,
		_cartas_box,
		lbl_melhorias,
		_melhorias_box,
		barra_acoes
	]
	
	for i in ordem.size():
		_layout.move_child(ordem[i], i)

	_montar_cartas()
	_sortear()
	_montar_meus()
	_atualizar()


func _rotulo_secao(texto: String) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", Color(0.65, 0.75, 0.90))
	return l

# --- Meus jokers (em cima) ---

func _criar_melhoria(
	id: String,
	nome: String,
	descricao: String,
	preco: int
) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(190, 145)

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.12, 0.17, 0.25, 0.98)
	estilo.border_color = Color(0.35, 0.65, 0.85, 0.9)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(12)
	estilo.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", estilo)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)

	var lbl_nome := Label.new()
	lbl_nome.text = nome
	lbl_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_nome.add_theme_font_size_override("font_size", 16)
	lbl_nome.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	box.add_child(lbl_nome)

	var lbl_desc := Label.new()
	lbl_desc.text = descricao
	lbl_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lbl_desc.add_theme_font_size_override("font_size", 13)
	lbl_desc.add_theme_color_override("font_color", Color(0.86, 0.90, 0.96))
	box.add_child(lbl_desc)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 36)
	_estilizar_botao(
		btn,
		Color(0.16, 0.45, 0.35, 0.95),
		Color(0.35, 0.88, 0.58, 1.0)
	)
	btn.pressed.connect(_comprar_melhoria.bind(id))
	box.add_child(btn)

	_melhorias_box.add_child(card)
	_botoes_melhorias[id] = {
		"botao": btn,
		"preco": preco
	}


func _comprar_melhoria(id: String) -> void:
	var preco_base: int = _botoes_melhorias[id]["preco"]
	var preco := Run.preco_final(preco_base)

	if Run.dinheiro < preco:
		return

	match id:
		"cura":
			Run.curar_jogador(0.30)

		"forca":
			Run.aumentar_forca_jogador()

		"vida":
			Run.aumentar_vida_jogador()

	Run.dinheiro -= preco
	_atualizar()

func _montar_meus() -> void:
	for f in _meus.get_children():
		_meus.remove_child(f)
		f.queue_free()

	if Run.slots.is_empty():
		var vazio := Label.new()
		vazio.text = "Nenhum coringa ainda"
		vazio.custom_minimum_size = Vector2(0, 90)
		vazio.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		vazio.add_theme_color_override("font_color", Color(0.6, 0.65, 0.72))
		_meus.add_child(vazio)
		return

	for j in Run.slots:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(150, 90)
		card.tooltip_text = j.desc   # passe o mouse para ver a descrição

		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color(0.11, 0.15, 0.23, 0.96)
		estilo.border_color = Color(0.85, 0.70, 0.30, 0.85)
		estilo.set_border_width_all(2)
		estilo.set_corner_radius_all(8)
		estilo.set_content_margin_all(8)
		card.add_theme_stylebox_override("panel", estilo)

		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 6)
		card.add_child(box)

		var nome := Label.new()
		nome.text = j.nome
		nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nome.size_flags_vertical = Control.SIZE_EXPAND_FILL
		nome.add_theme_font_size_override("font_size", 14)
		nome.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
		box.add_child(nome)

		var btn := Button.new()
		btn.text = "Vender ($%d)" % Run.valor_venda(j)
		btn.custom_minimum_size = Vector2(0, 30)
		_estilizar_botao(btn, Color(0.62, 0.22, 0.22, 0.95), Color(0.95, 0.45, 0.45, 1.0))
		btn.pressed.connect(_vender.bind(j))
		box.add_child(btn)

		_meus.add_child(card)

func _vender(j: JokerData) -> void:
	Run.vender(j)
	_montar_meus()
	_atualizar()

# --- Cartas ---

func _montar_cartas() -> void:
	for naipe in CardData.Naipe.values():
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(150, 52)
		_estilizar_botao(btn, Color(0.20, 0.30, 0.50, 0.95), Color(0.55, 0.75, 1.0, 1.0))
		var oferta := {"naipe": naipe, "valor": randi_range(1, 13), "btn": btn}
		btn.pressed.connect(_comprar_carta.bind(oferta))
		_cartas_box.add_child(btn)
		_ofertas_carta.append(oferta)

func _nome_naipe(n: int) -> String:
	return str(CardData.Naipe.find_key(n)).capitalize()

func _comprar_carta(oferta: Dictionary) -> void:
	var preco := Run.preco_final(CUSTO_CARTA)
	if Run.dinheiro < preco:
		return
	Run.dinheiro -= preco
	Run.adicionar_carta(oferta["naipe"], oferta["valor"])
	oferta["valor"] = randi_range(1, 13)   # sorteia a próxima carta daquele naipe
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
	_montar_meus()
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
	_lbl_dinheiro.text = "  $ %d   |   Coringas: %d/%d   |   Baralho: %d  " % [Run.dinheiro, Run.slots.size(), Run.MAX_SLOTS, 52 + Run.cartas_extras.size()]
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
	
	var custo_carta := Run.preco_final(CUSTO_CARTA)
	for o in _ofertas_carta:
		var b: Button = o["btn"]
		b.text = "%s %d ($%d)" % [_nome_naipe(o["naipe"]), o["valor"], custo_carta]
		b.disabled = Run.dinheiro < custo_carta

	_btn_reroll.text = "Reroll (grátis)" if gratis > 0 else "Reroll ($%d)" % custo
	_btn_reroll.disabled = gratis == 0 and Run.dinheiro < custo
	
	for id in _botoes_melhorias:
		var dados: Dictionary = _botoes_melhorias[id]
		var btn: Button = dados["botao"]
		var preco := Run.preco_final(dados["preco"])

		match id:
			"cura":
				btn.text = "Curar ($%d)" % preco

			"forca":
				btn.text = "Comprar ($%d)" % preco

			"vida":
				btn.text = "Comprar ($%d)" % preco

		btn.disabled = Run.dinheiro < preco

	# Atualiza os valores permanentes exibidos na loja.
	_lbl_dinheiro.text = (
		"  $ %d   |   Coringas: %d/%d   |   Baralho: %d  "
		% [
			Run.dinheiro,
			Run.slots.size(),
			Run.MAX_SLOTS,
			52 + Run.cartas_extras.size()
		]
	)
