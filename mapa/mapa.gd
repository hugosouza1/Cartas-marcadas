extends Node2D

const CORES_TIPO := {
	NoMapa.Tipo.INICIO:  Color(0.20, 0.65, 0.90),
	NoMapa.Tipo.FACIL:   Color(0.22, 0.72, 0.42),
	NoMapa.Tipo.MEDIO:   Color(0.90, 0.68, 0.18),
	NoMapa.Tipo.DIFICIL: Color(0.88, 0.26, 0.28),
	NoMapa.Tipo.LOJA:    Color(0.68, 0.35, 0.90),
	NoMapa.Tipo.BOSS:    Color(0.95, 0.12, 0.35),
}

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.08, 0.10, 0.15))
	$Nos.z_index = 2
	_estilizar_hud()

	for no in Run.mapa:
		var liberado := _acessivel(no)
		var btn := Button.new()
		var tam := Vector2(104, 104) if no.tipo == NoMapa.Tipo.BOSS else Vector2(84, 84)
		btn.custom_minimum_size = tam
		btn.size = tam
		btn.position = no.posicao - tam / 2.0
		btn.pivot_offset = tam / 2.0
		btn.disabled = not liberado
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if liberado else Control.CURSOR_ARROW

		var texto := _rotulo(no.tipo)
		if no.visitado:
			texto += "\n✓"
		btn.text = texto

		_estilizar_no(btn, no, liberado)
		btn.pressed.connect(Run.entrar_no.bind(no))
		$Nos.add_child(btn)

		if liberado:
			_animar_pulso(btn)

	queue_redraw()

func _draw() -> void:
	# Grade sutil de fundo para dar estética de rede / sistema
	var cor_grade := Color(1.0, 1.0, 1.0, 0.03)
	for x in range(-1200, 1201, 80):
		draw_line(Vector2(x, -900), Vector2(x, 900), cor_grade, 1.0)
	for y in range(-900, 901, 80):
		draw_line(Vector2(-1200, y), Vector2(1200, y), cor_grade, 1.0)

	# Conexões entre os nós
	for no in Run.mapa:
		for v in no.vizinhos:
			if v > no.id:
				var outro: NoMapa = Run.mapa[v]
				var caminho_ativo := (no.visitado and _acessivel(outro)) or (outro.visitado and _acessivel(no))
				var caminho_feito := no.visitado and outro.visitado

				var cor_linha := Color(0.35, 0.42, 0.55, 0.45)
				var largura := 3.0
				if caminho_ativo:
					cor_linha = Color(0.35, 0.85, 1.0, 0.95)
					largura = 5.0
				elif caminho_feito:
					cor_linha = Color(0.45, 0.75, 0.60, 0.65)
					largura = 4.0

				draw_line(no.posicao, outro.posicao, cor_linha, largura, true)

func _estilizar_no(btn: Button, no: NoMapa, liberado: bool) -> void:
	var cor_base: Color = CORES_TIPO.get(no.tipo, Color.SLATE_GRAY)
	var raio_borda := 52 if no.tipo == NoMapa.Tipo.BOSS else 42

	var estilo := StyleBoxFlat.new()
	estilo.set_corner_radius_all(raio_borda)
	estilo.set_border_width_all(3 if liberado else 2)

	if liberado:
		estilo.bg_color = cor_base.darkened(0.25)
		estilo.border_color = Color(1.0, 0.95, 0.65, 1.0)
		estilo.shadow_color = Color(cor_base.r, cor_base.g, cor_base.b, 0.45)
		estilo.shadow_size = 10
		btn.add_theme_color_override("font_color", Color.WHITE)
	elif no.visitado:
		estilo.bg_color = cor_base.darkened(0.68)
		estilo.border_color = Color(0.45, 0.75, 0.60, 0.7)
		btn.add_theme_color_override("font_disabled_color", Color(0.75, 0.88, 0.80, 0.85))
	else:
		estilo.bg_color = cor_base.darkened(0.62)
		estilo.border_color = cor_base.darkened(0.25)
		btn.add_theme_color_override("font_disabled_color", Color(0.85, 0.88, 0.92, 0.55))

	var estilo_hover := estilo.duplicate()
	estilo_hover.bg_color = cor_base
	estilo_hover.border_color = Color.WHITE
	estilo_hover.shadow_size = 14

	btn.add_theme_stylebox_override("normal", estilo)
	btn.add_theme_stylebox_override("hover", estilo_hover)
	btn.add_theme_stylebox_override("pressed", estilo)
	btn.add_theme_stylebox_override("disabled", estilo)
	btn.add_theme_font_size_override("font_size", 16 if no.tipo == NoMapa.Tipo.BOSS else 14)

func _animar_pulso(btn: Button) -> void:
	var tw := create_tween().set_loops()
	tw.tween_property(btn, "scale", Vector2(1.07, 1.07), 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _estilizar_hud() -> void:
	var lbl: Label = $HUD/LabelDinheiro
	lbl.position = Vector2(24, 20)
	#lbl.text = "  $ %d   |   Coringas: %d/%d  " % [Run.dinheiro, Run.slots.size(), Run.MAX_SLOTS if "MAX_SLOTS" in Run else 4]
	lbl.text = "  Loop %d   |   $ %d   |   Coringas: %d/%d  " % [Run.loop + 1, Run.dinheiro, Run.slots.size(), Run.MAX_SLOTS]
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))

	var painel_hud := StyleBoxFlat.new()
	painel_hud.bg_color = Color(0.11, 0.14, 0.22, 0.92)
	painel_hud.border_color = Color(0.85, 0.70, 0.30, 0.85)
	painel_hud.set_border_width_all(2)
	painel_hud.set_corner_radius_all(8)
	painel_hud.content_margin_left = 10
	painel_hud.content_margin_right = 10
	painel_hud.content_margin_top = 8
	painel_hud.content_margin_bottom = 8
	lbl.add_theme_stylebox_override("normal", painel_hud)

func _acessivel(no: NoMapa) -> bool:
	if no.visitado:
		return false
	if not Run.mapa[0].visitado:
		return no.id == 0
	for v in no.vizinhos:
		if Run.mapa[v].visitado:
			return true
	return false

func _rotulo(t: NoMapa.Tipo) -> String:
	return {
		NoMapa.Tipo.INICIO: "Início", NoMapa.Tipo.FACIL: "Fácil",
		NoMapa.Tipo.MEDIO: "Médio", NoMapa.Tipo.DIFICIL: "Difícil",
		NoMapa.Tipo.LOJA: "Loja", NoMapa.Tipo.BOSS: "BOSS",
	}[t]
