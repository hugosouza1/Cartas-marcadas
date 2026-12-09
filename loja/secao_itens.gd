class_name SecaoItens
extends SecaoLoja

# Paleta de cores para os cards (ajuste conforme a estética do seu jogo)
const COR_VIDA := Color("2ecc71")      # Verde
const COR_FORCA := Color("e74c3c")     # Vermelho
const COR_CURA := Color("3498db")      # Azul/Ciano
const COR_FUNDO_CARD := Color(0.12, 0.13, 0.16, 0.95)
const COR_FUNDO_HOVER := Color(0.18, 0.20, 0.25, 1.0)
const COR_DESABILITADO := Color(0.35, 0.35, 0.38, 0.6)

var _fileira_itens: HBoxContainer
var _lbl_cura: Label
var _barra_vida: ProgressBar
var _fileira_cura: HBoxContainer


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

	_titulo("MELHORIAS PERMANENTES")
	_fileira_itens = _fileira()
	_fileira_itens.alignment = BoxContainer.ALIGNMENT_CENTER
	_fileira_itens.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fileira_itens.add_theme_constant_override("separation", 20)

	add_spacer(false) # Pequeno respiro entre as categorias

	# Cabeçalho da Cura centralizado com barra de vida integrada
	var header_cura := HBoxContainer.new()
	header_cura.alignment = BoxContainer.ALIGNMENT_CENTER
	header_cura.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_cura.add_theme_constant_override("separation", 12)
	add_child(header_cura)

	_lbl_cura = Label.new()
	_lbl_cura.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_cura.add_theme_font_size_override("font_size", 16)
	header_cura.add_child(_lbl_cura)

	_barra_vida = _criar_barra_vida()
	header_cura.add_child(_barra_vida)

	_fileira_cura = _fileira()
	_fileira_cura.alignment = BoxContainer.ALIGNMENT_CENTER
	_fileira_cura.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fileira_cura.add_theme_constant_override("separation", 12)


func atualizar() -> void:
	_atualizar_melhorias()
	_atualizar_curas()


func _atualizar_melhorias() -> void:
	_limpar(_fileira_itens)

	var preco_vida := Run.preco_item_vida()
	var preco_forca := Run.preco_item_forca()

	var vida_antes := Run.vida_maxima_jogador()
	var vida_depois := int(round(Run.VIDA_BASE * Run.multiplicador_vida * Run.BONUS_VIDA))

	var card_vida := _criar_card_item(
		"♥ VIDA MÁXIMA",
		"+%d%%" % _pct(Run.BONUS_VIDA),
		"%d → %d HP" % [vida_antes, vida_depois],
		preco_vida,
		COR_VIDA,
		"Aumenta a vida máxima e cura a diferença.",
		Run.dinheiro < preco_vida
	)
	card_vida.pressed.connect(_comprar_vida)
	_fileira_itens.add_child(card_vida)

	var card_forca := _criar_card_item(
		"⚔ FORÇA",
		"+%d%%" % _pct(Run.BONUS_FORCA),
		"Dano: x%.2f → x%.2f" % [Run.multiplicador_dano, Run.multiplicador_dano * Run.BONUS_FORCA],
		preco_forca,
		COR_FORCA,
		"Aumenta permanentemente o multiplicador de dano.",
		Run.dinheiro < preco_forca
	)
	card_forca.pressed.connect(_comprar_forca)
	_fileira_itens.add_child(card_forca)


func _atualizar_curas() -> void:
	_limpar(_fileira_cura)

	var maxima := Run.vida_maxima_jogador()
	var atual := maxima if Run.vida_atual < 0 else Run.vida_atual
	var cheia := Run.vida_cheia()

	_lbl_cura.text = "CURA (%d/%d HP)" % [atual, maxima]
	_barra_vida.max_value = maxima
	_barra_vida.value = atual

	for i in Run.CURAS.size():
		var c: Dictionary = Run.CURAS[i]
		var preco := Run.preco_cura(i)
		var cura := int(round(maxima * c["percentual"]))
		var pct := int(round(c["percentual"] * 100.0))

		var dica := "Recupera até %d de vida." % cura
		if cheia:
			dica = "Sua vida já está cheia."

		var card := _criar_card_item(
			"✚ %s" % c["nome"].to_upper(),
			"+%d%% HP" % pct,
			"Recupera ~%d vida" % cura,
			preco,
			COR_CURA,
			dica,
			cheia or Run.dinheiro < preco
		)
		card.pressed.connect(_comprar_cura.bind(i))
		_fileira_cura.add_child(card)


# --- CONSTRUTORES DE UI ESTILIZADA ---

func _criar_card_item(
	titulo: String,
	destaque: String,
	subtitulo: String,
	preco: int,
	cor_tema: Color,
	tooltip: String,
	desabilitado: bool
) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(165, 115)
	btn.tooltip_text = tooltip
	btn.disabled = desabilitado
	btn.mouse_default_cursor_shape = Control.CURSOR_ARROW if desabilitado else Control.CURSOR_POINTING_HAND

	# Estilos do botão (Normal, Hover, Pressed, Disabled)
	var cor_borda := COR_DESABILITADO if desabilitado else cor_tema
	btn.add_theme_stylebox_override("normal", _estilo_card(COR_FUNDO_CARD, cor_borda, 2))
	btn.add_theme_stylebox_override("hover", _estilo_card(COR_FUNDO_HOVER, cor_tema.lightened(0.2), 2))
	btn.add_theme_stylebox_override("pressed", _estilo_card(COR_FUNDO_CARD.darkened(0.2), cor_tema, 3))
	btn.add_theme_stylebox_override("disabled", _estilo_card(COR_FUNDO_CARD * Color(1, 1, 1, 0.5), COR_DESABILITADO, 1))

	# Layout interno do Card
	var margem := MarginContainer.new()
	margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	margem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margem.add_theme_constant_override("margin_left", 10)
	margem.add_theme_constant_override("margin_right", 10)
	margem.add_theme_constant_override("margin_top", 8)
	margem.add_theme_constant_override("margin_bottom", 8)
	btn.add_child(margem)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 2)
	margem.add_child(vbox)

	# 1. Título pequeno no topo
	var lbl_titulo := Label.new()
	lbl_titulo.text = titulo
	lbl_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_titulo.add_theme_font_size_override("font_size", 11)
	lbl_titulo.add_theme_color_override("font_color", Color(0.75, 0.78, 0.82) if not desabilitado else Color(0.5, 0.5, 0.5))
	vbox.add_child(lbl_titulo)

	# 2. Valor principal em destaque (ex: +15%)
	var lbl_destaque := Label.new()
	lbl_destaque.text = destaque
	lbl_destaque.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_destaque.add_theme_font_size_override("font_size", 22)
	lbl_destaque.add_theme_color_override("font_color", cor_tema if not desabilitado else Color(0.55, 0.55, 0.55))
	vbox.add_child(lbl_destaque)

	# 3. Subtítulo informativo (ex: 100 -> 115 HP)
	var lbl_sub := Label.new()
	lbl_sub.text = subtitulo
	lbl_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_sub.add_theme_font_size_override("font_size", 11)
	lbl_sub.add_theme_color_override("font_color", Color(0.65, 0.68, 0.72))
	vbox.add_child(lbl_sub)

	# Empurra o preço para a base do card
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(spacer)

	# 4. Etiqueta de Preço no rodapé
	var lbl_preco := Label.new()
	lbl_preco.text = "%d $" % preco
	lbl_preco.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_preco.add_theme_font_size_override("font_size", 14)
	var pode_pagar := Run.dinheiro >= preco
	lbl_preco.add_theme_color_override("font_color", Color("f1c40f") if pode_pagar else Color("e74c3c"))
	vbox.add_child(lbl_preco)

	return btn


func _estilo_card(cor_fundo: Color, cor_borda: Color, largura_borda: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = cor_fundo
	sb.border_color = cor_borda
	sb.set_border_width_all(largura_borda)
	sb.set_corner_radius_all(8)
	return sb


func _criar_barra_vida() -> ProgressBar:
	var pb := ProgressBar.new()
	pb.custom_minimum_size = Vector2(140, 14)
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pb.show_percentage = false

	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.1, 0.1, 0.12, 0.9)
	fundo.set_corner_radius_all(4)

	var preenchimento := StyleBoxFlat.new()
	preenchimento.bg_color = COR_VIDA
	preenchimento.set_corner_radius_all(4)

	pb.add_theme_stylebox_override("background", fundo)
	pb.add_theme_stylebox_override("fill", preenchimento)
	return pb


# --- LÓGICA DE COMPRA (MANTIDA) ---

func _pct(bonus: float) -> int:
	return int(round((bonus - 1.0) * 100.0))


func _comprar_vida() -> void:
	if Run.comprar_item_vida():
		mudou.emit()


func _comprar_forca() -> void:
	if Run.comprar_item_forca():
		mudou.emit()


func _comprar_cura(i: int) -> void:
	if Run.comprar_cura(i):
		mudou.emit()
