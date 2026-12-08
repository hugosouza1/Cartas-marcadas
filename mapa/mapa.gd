extends Node2D

const CENA_CAIXA_DIALOGO = preload("res://dialogos/caixaDialogo.tscn")

var caixa_dialogo: CanvasLayer
var gerenciador_dialogos: GerenciadorDialogos

var ato_atual: Run.Ato
var dialogo_em_andamento := false

const CORES_TIPO := {
	NoMapa.Tipo.INICIO:  Color(0.20, 0.65, 0.90),
	NoMapa.Tipo.FACIL:   Color(0.22, 0.72, 0.42),
	NoMapa.Tipo.MEDIO:   Color(0.90, 0.68, 0.18),
	NoMapa.Tipo.DIFICIL: Color(0.88, 0.26, 0.28),
	NoMapa.Tipo.LOJA:    Color(0.68, 0.35, 0.90),
	NoMapa.Tipo.BOSS:    Color(0.95, 0.12, 0.35),
	NoMapa.Tipo.RELIQUIA: Color(1.062, 1.011, 0.306, 1.0),
}

var _arrastando := false
var _ultima_posicao_mouse := Vector2.ZERO
var _deslocamento_mapa := Vector2.ZERO

func _ready() -> void:	
	RenderingServer.set_default_clear_color(Color(0.08, 0.10, 0.15))
	$Nos.z_index = 2
	_estilizar_hud()
	_criar_dica_arrastar()
	
	ato_atual = Run.ato_atual

	_inicializar_dialogos()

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
		if no.tipo == NoMapa.Tipo.RELIQUIA:
			btn.pressed.connect(_resolver_reliquia.bind(no))
		else:
			btn.pressed.connect(_ao_clicar_no.bind(no))
		$Nos.add_child(btn)

		if liberado:
			_animar_pulso(btn)

	_centralizar_no_inicio()
	get_viewport().size_changed.connect(_centralizar_no_inicio)
	
	match Run.origem_mapa:
		Run.OrigemMapa.NOVO_ATO:
			_iniciar_dialogo_abertura()
			await gerenciador_dialogos.dialogo_concluido

		Run.OrigemMapa.RETORNO_EVENTO:
			pass

		Run.OrigemMapa.VITORIA_BOSS:
			_iniciar_dialogo_encerramento()
			await gerenciador_dialogos.dialogo_concluido
	
func _criar_dica_arrastar() -> void:
	var painel := PanelContainer.new()
	painel.position = Vector2(1600 - 270, 24)
	painel.custom_minimum_size = Vector2(245, 0)
	painel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.11, 0.14, 0.22, 0.90)
	estilo.border_color = Color(0.85, 0.70, 0.30, 0.85)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(8)
	estilo.content_margin_left = 12
	estilo.content_margin_right = 12
	estilo.content_margin_top = 9
	estilo.content_margin_bottom = 9
	painel.add_theme_stylebox_override("panel", estilo)

	var texto := Label.new()
	texto.text = "SEGURE O BOTÃO DIREITO\nE ARRASTE PARA EXPLORAR"
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.add_theme_font_size_override("font_size", 13)
	texto.add_theme_color_override("font_color", Color(1.0, 0.92, 0.70))
	texto.mouse_filter = Control.MOUSE_FILTER_IGNORE

	painel.add_child(texto)
	$HUD.add_child(painel)

func _centralizar_no_inicio() -> void:
	if Run.mapa.is_empty():
		return

	var no_inicial: NoMapa = _obter_no_inicio()

	# Centro da tela convertido para coordenadas locais do mapa.
	var centro_viewport := get_viewport_rect().size / 2.0
	var centro_global := get_viewport().get_canvas_transform().affine_inverse() * centro_viewport
	var centro_local := to_local(centro_global)

	_deslocamento_mapa = centro_local - no_inicial.posicao
	$Nos.position = _deslocamento_mapa

	queue_redraw()

func _obter_no_inicio() -> NoMapa:
	for no in Run.mapa:
		if no.tipo == NoMapa.Tipo.INICIO:
			return no
	return Run.mapa[0]
	
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_arrastando = event.pressed
			_ultima_posicao_mouse = event.position

	elif event is InputEventMouseMotion and _arrastando:
		var deslocamento: Vector2 = event.position - _ultima_posicao_mouse

		_deslocamento_mapa += deslocamento
		_ultima_posicao_mouse = event.position

		$Nos.position = _deslocamento_mapa
		queue_redraw()
			
func _draw() -> void:
	# Grade sutil de fundo para dar estética de rede / sistema
	var cor_grade := Color(1.0, 1.0, 1.0, 0.03)
	for x in range(-1200, 1201, 80):
		draw_line(Vector2(x, -900), Vector2(x, 900), cor_grade, 1.0)
	for y in range(-900, 901, 80):
		draw_line(Vector2(-1200, y), Vector2(1200, y), cor_grade, 1.0)
	draw_set_transform(_deslocamento_mapa)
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
	
	
	draw_set_transform(Vector2.ZERO)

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
		NoMapa.Tipo.RELIQUIA: "Relíquia",
	}[t]
		
func _resolver_reliquia(no: NoMapa) -> void:
	if no.visitado:
		return

	no.visitado = true

	var mensagem := ""
	var recompensa := randi_range(0, 3)

	match recompensa:
		0:
			# Dinheiro.
			var quantidade := randi_range(25, 45)
			Run.dinheiro += quantidade
			mensagem = "Você encontrou moedas antigas escondidas nas ruínas!\n\n+%d moedas" % quantidade

		1:
			# Cura.
			Run.curar_jogador(0.25)
			mensagem = "Uma fonte sagrada restaurou parte de sua energia!\n\n+25% de vida máxima"

		2:
			# Carta.
			var naipes: Array = CardData.Naipe.values()
			var naipe = naipes[randi_range(0, naipes.size() - 1)]
			var valor := randi_range(1, 13)

			Run.adicionar_carta(naipe, valor)
			mensagem = "Você encontrou uma carta antiga!\n\n%s %d" % [str(CardData.Naipe.find_key(naipe)).capitalize(), valor]

		3:
			# Coringa.
			var pool: Array = JokersDB.todos().filter(
				func(j: JokerData) -> bool:
					return not Run.slots.any(
						func(s: JokerData) -> bool:
							return s.id == j.id
					)
			)

			pool.shuffle()

			if Run.slots.size() < Run.MAX_SLOTS and not pool.is_empty():
				var joker: JokerData = pool[0]

				if Run.equipar(joker):
					mensagem = "Você encontrou uma relíquia de grande poder!\n\nCoringa adquirido: %s" % joker.nome
				else:
					Run.dinheiro += 35
					mensagem = "A relíquia não pôde ser carregada.\n\n+35 moedas"
			else:
				Run.dinheiro += 35
				mensagem = "A relíquia não pôde ser carregada.\n\n+35 moedas"

	# Atualiza o mapa depois de confirmar.
	var dialogo := AcceptDialog.new()
	dialogo.title = "Relíquia de Hades"
	dialogo.dialog_text = mensagem
	dialogo.confirmed.connect(
		func():
			get_tree().reload_current_scene()
	)

	add_child(dialogo)
	dialogo.popup_centered()

func _ao_clicar_no(no: NoMapa) -> void:
	if dialogo_em_andamento:
		return

	if no.tipo == NoMapa.Tipo.BOSS:
		dialogo_em_andamento = gerenciador_dialogos.iniciar_dialogo(ato_atual, GerenciadorDialogos.Momento.ANTES_BOSS)

		if dialogo_em_andamento:
			await gerenciador_dialogos.dialogo_concluido

	Run.entrar_no(no)

func _inicializar_dialogos() -> void:
	caixa_dialogo = CENA_CAIXA_DIALOGO.instantiate()
	add_child(caixa_dialogo)

	gerenciador_dialogos = GerenciadorDialogos.new()
	gerenciador_dialogos.caixa_dialogo = caixa_dialogo

	add_child(gerenciador_dialogos)

	gerenciador_dialogos.dialogo_concluido.connect(
		_ao_concluir_dialogo
	)
	
func _ao_concluir_dialogo() -> void:
	dialogo_em_andamento = false

	if Run.origem_mapa != Run.OrigemMapa.VITORIA_BOSS:
		return

	Run.dialogo_pos_boss_pendente = false

	if Run.ato_atual == Run.Ato.ATO_3:
		Run.encerrar_sequencia()
		Run.origem_mapa = Run.OrigemMapa.RETORNO_EVENTO
		get_tree().change_scene_to_file("res://inicio/inicio.tscn")
		return

	Run.avancar_ato()
	Run.mapa = GeradorMapa.gerar(randi())

	Run.origem_mapa = Run.OrigemMapa.NOVO_ATO

	get_tree().change_scene_to_file("res://mapa/mapa.tscn")

func _iniciar_dialogo_abertura() -> bool:
	dialogo_em_andamento = gerenciador_dialogos.iniciar_dialogo(ato_atual, GerenciadorDialogos.Momento.ABERTURA)

	return dialogo_em_andamento
	
func _iniciar_dialogo_encerramento() -> bool:
	dialogo_em_andamento = gerenciador_dialogos.iniciar_dialogo(ato_atual, GerenciadorDialogos.Momento.ENCERRAMENTO)

	if not dialogo_em_andamento:
		_ao_concluir_dialogo()
		return false

	return true

	if not dialogo_em_andamento:
		_ao_concluir_dialogo()
