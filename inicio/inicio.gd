extends Control

@onready var _fundo: ColorRect = $ColorRect
@onready var _titulo: Label = $Label
@onready var _btn_jogar: Button = $BotaoJogar

func _ready() -> void:
	_fundo.color = Color(0.08, 0.10, 0.15)

	# Cria um cartão central estilizado para abrigar o título e os botões
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(460, 340)

	var estilo_card := StyleBoxFlat.new()
	estilo_card.bg_color = Color(0.11, 0.14, 0.22, 0.96)
	estilo_card.border_color = Color(0.85, 0.70, 0.30, 0.90)
	estilo_card.set_border_width_all(3)
	estilo_card.set_corner_radius_all(16)
	estilo_card.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	estilo_card.shadow_size = 16
	estilo_card.content_margin_left = 36
	estilo_card.content_margin_right = 36
	estilo_card.content_margin_top = 32
	estilo_card.content_margin_bottom = 32
	card.add_theme_stylebox_override("panel", estilo_card)
	centro.add_child(card)

	var coluna := VBoxContainer.new()
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 18)
	card.add_child(coluna)

	# Reaproveita o Label existente como título principal
	_titulo.reparent(coluna)
	_titulo.custom_minimum_size = Vector2.ZERO
	_titulo.text = "ÁTHEOS"
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.add_theme_font_size_override("font_size", 54)
	_titulo.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))

	var subtitulo := Label.new()
	subtitulo.text = "Cartas × Deuses × Estruturas de Dados"
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitulo.add_theme_font_size_override("font_size", 15)
	subtitulo.add_theme_color_override("font_color", Color(0.75, 0.82, 0.92))
	coluna.add_child(subtitulo)

	var sep := HSeparator.new()
	sep.modulate = Color(1.0, 0.88, 0.45, 0.35)
	coluna.add_child(sep)

	# Reaproveita o BotaoJogar existente
	_btn_jogar.reparent(coluna)
	_btn_jogar.text = "INICIAR RUN"
	_btn_jogar.custom_minimum_size = Vector2(240, 54)
	_btn_jogar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_btn_jogar.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_estilizar_botao(_btn_jogar, Color(0.16, 0.58, 0.36, 0.98), Color(0.40, 0.92, 0.62, 1.0), 20)
	_btn_jogar.pressed.connect(Run.nova_run)

	var btn_sair := Button.new()
	btn_sair.text = "Sair"
	btn_sair.custom_minimum_size = Vector2(160, 40)
	btn_sair.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_sair.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_estilizar_botao(btn_sair, Color(0.16, 0.20, 0.28, 0.90), Color(0.55, 0.65, 0.80, 0.75), 15)
	btn_sair.pressed.connect(get_tree().quit)
	coluna.add_child(btn_sair)

	# Pulso suave no botão principal
	await get_tree().process_frame
	_btn_jogar.pivot_offset = _btn_jogar.size / 2.0
	var tw := create_tween().set_loops()
	tw.tween_property(_btn_jogar, "scale", Vector2(1.04, 1.04), 0.65).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_btn_jogar, "scale", Vector2(1.0, 1.0), 0.65).set_trans(Tween.TRANS_SINE)

func _estilizar_botao(btn: Button, cor_fundo: Color, cor_borda: Color, tam_fonte: int) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = cor_fundo
	normal.border_color = cor_borda
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)

	var hover := normal.duplicate()
	hover.bg_color = cor_fundo.lightened(0.14)
	hover.border_color = Color.WHITE

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", normal)
	btn.add_theme_font_size_override("font_size", tam_fonte)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
