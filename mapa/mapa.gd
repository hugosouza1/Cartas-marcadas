extends Node2D

const CENA_CAIXA_DIALOGO = preload("res://dialogos/caixaDialogo.tscn")

var caixa_dialogo: CanvasLayer
var gerenciador_dialogos: GerenciadorDialogos

var ato_atual: Run.Ato
var dialogo_em_andamento := false

const SHADER_MASCARA_CIRCULAR = preload(
	"res://mapa/shaders/marcara_circular.gdshader"
)

const CORES_TIPO := {
	NoMapa.Tipo.INICIO: Color(0.20, 0.65, 0.90),
	NoMapa.Tipo.FACIL: Color(0.22, 0.72, 0.42),
	NoMapa.Tipo.MEDIO: Color(0.90, 0.68, 0.18),
	NoMapa.Tipo.DIFICIL: Color(0.88, 0.26, 0.28),
	NoMapa.Tipo.LOJA: Color(0.68, 0.35, 0.90),
	NoMapa.Tipo.BOSS: Color(0.95, 0.12, 0.35),
	NoMapa.Tipo.RELIQUIA: Color(1.062, 1.011, 0.306, 1.0),
}


const SPRITES_TIPO := {
	NoMapa.Tipo.INICIO: preload("res://assets/sprites/mapa/inicioMapa.png"),
	NoMapa.Tipo.FACIL: preload("res://assets/sprites/mapa/facilMapa.png"),
	NoMapa.Tipo.MEDIO: preload("res://assets/sprites/mapa/medioMapa.png"),
	NoMapa.Tipo.DIFICIL: preload("res://assets/sprites/mapa/dicilMapa.png"),
	NoMapa.Tipo.LOJA: preload("res://assets/sprites/mapa/lojaMapa.png"),
	NoMapa.Tipo.BOSS: preload("res://assets/sprites/mapa/chefeMapa.png"),
	NoMapa.Tipo.RELIQUIA: preload("res://assets/sprites/mapa/reliquiaMapa.png"),
}

const SIMBOLOS_TIPO := {
	NoMapa.Tipo.INICIO: "⌂",
	NoMapa.Tipo.FACIL: "⚔",
	NoMapa.Tipo.MEDIO: "🛡",
	NoMapa.Tipo.DIFICIL: "☠",
	NoMapa.Tipo.LOJA: "$",
	NoMapa.Tipo.BOSS: "♛",
	NoMapa.Tipo.RELIQUIA: "✦",
}

var _limite_fundo := Rect2()
var _centro_fundo := Vector2.ZERO

var _limite_mapa := Rect2()
const MARGEM_MAPA := Vector2(350, 250)

const ZOOM_MIN := 0.45
const ZOOM_MAX := 1.2
const ZOOM_PASSO := 1.1

var _arrastando := false
var _ultima_posicao_mouse := Vector2.ZERO
var _deslocamento_mapa := Vector2.ZERO


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.08, 0.10, 0.15))
	$Nos.z_index = 2
	_estilizar_hud()
	_estilizar_dica()
	$Conexoes.draw.connect(_desenhar_conexoes)

	ato_atual = Run.ato_atual

	_inicializar_dialogos()

	for no in Run.mapa:
		var liberado := _acessivel(no)
		var btn := Button.new()

		var tam := Vector2(160, 160) if no.tipo == NoMapa.Tipo.BOSS else Vector2(140, 140)

		btn.custom_minimum_size = tam
		btn.size = tam
		btn.position = no.posicao - tam / 2.0
		btn.pivot_offset = tam / 2.0

		btn.disabled = not liberado
		btn.mouse_default_cursor_shape = (
			Control.CURSOR_POINTING_HAND if liberado
			else Control.CURSOR_ARROW
		)

		# Sprite correspondente ao tipo do nó.
		btn.text = ""

		var sprite := TextureRect.new()
		sprite.texture = SPRITES_TIPO[no.tipo]
		sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

		# Tamanho da imagem.
		var tamanho_sprite := 150.0 if no.tipo == NoMapa.Tipo.BOSS else 132.0

		sprite.size = Vector2(tamanho_sprite, tamanho_sprite)
		sprite.position = (tam - sprite.size) / 2.0

		# Aplica a máscara circular; desfoca e escurece somente os nós já visitados.
		var material := ShaderMaterial.new()
		material.shader = SHADER_MASCARA_CIRCULAR

		if no.visitado:
			material.set_shader_parameter("blur_amount", 2.4)
			material.set_shader_parameter("dim_amount", 0.35)
			sprite.modulate = Color(0.55, 0.52, 0.48, 0.55)
		else:
			material.set_shader_parameter("blur_amount", 0.0)
			material.set_shader_parameter("dim_amount", 1.0)
			sprite.modulate = Color.WHITE

		sprite.material = material

		sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(sprite)

		_estilizar_no(btn, no, liberado)

		# Marca os nós já visitados.
		if no.visitado:
			var marca := Label.new()
			marca.text = "✓"
			marca.position = Vector2(tam.x - 27, tam.y - 29)
			marca.size = Vector2(24, 24)
			marca.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			marca.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			marca.add_theme_font_size_override("font_size", 20)
			marca.add_theme_color_override("font_color", Color(0.45, 0.85, 0.50, 0.90))
			marca.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(marca)

		if no.tipo == NoMapa.Tipo.RELIQUIA:
			btn.pressed.connect(_resolver_reliquia.bind(no))
		else:
			btn.pressed.connect(_ao_clicar_no.bind(no))

		$Nos.add_child(btn)

		if liberado:
			_animar_pulso(btn)

	_calcular_limites_mapa()
	_ajustar_fundo()
	_centralizar_no_inicio()

	get_viewport().size_changed.connect(_ao_redimensionar)

	match Run.origem_mapa:
		Run.OrigemMapa.NOVO_ATO:
			if _iniciar_dialogo_abertura():
				await gerenciador_dialogos.dialogo_concluido

		Run.OrigemMapa.RETORNO_EVENTO:
			pass

		Run.OrigemMapa.VITORIA_BOSS:
			if _iniciar_dialogo_encerramento():
				await gerenciador_dialogos.dialogo_concluido


func _aplicar_deslocamento() -> void:
	_limitar_deslocamento()

	$Fundo.position = _centro_fundo + _deslocamento_mapa
	$Conexoes.position = _deslocamento_mapa
	$Nos.position = _deslocamento_mapa

	queue_redraw()


func _ao_redimensionar() -> void:
	_ajustar_fundo()
	_centralizar_no_inicio()


func _limitar_deslocamento() -> void:
	var meia_tela: Vector2 = get_viewport_rect().size / $Camera2D.zoom / 2.0
	var minimo := meia_tela - _limite_fundo.end
	var maximo := -meia_tela - _limite_fundo.position
	var centro := _limite_fundo.get_center()

	_deslocamento_mapa.x = _limitar_eixo(_deslocamento_mapa.x, minimo.x, maximo.x, centro.x)
	_deslocamento_mapa.y = _limitar_eixo(_deslocamento_mapa.y, minimo.y, maximo.y, centro.y)


# Se o pergaminho for menor que a tela nesse eixo, centraliza em vez de limitar.
func _limitar_eixo(v: float, minimo: float, maximo: float, centro: float) -> float:
	return -centro if minimo > maximo else clampf(v, minimo, maximo)


func _calcular_limites_mapa() -> void:
	if Run.mapa.is_empty():
		return

	var menor := Vector2(INF, INF)
	var maior := Vector2(-INF, -INF)

	for no in Run.mapa:
		menor.x = min(menor.x, no.posicao.x)
		menor.y = min(menor.y, no.posicao.y)
		maior.x = max(maior.x, no.posicao.x)
		maior.y = max(maior.y, no.posicao.y)

	menor -= MARGEM_MAPA
	maior += MARGEM_MAPA

	_limite_mapa = Rect2(menor, maior - menor)


func _ajustar_fundo() -> void:
	var visivel: Vector2 = get_viewport_rect().size / $Camera2D.zoom

	# O fundo cobre o grafo (com margem) e nunca é menor que a tela.
	var alvo := Vector2(
		maxf(_limite_mapa.size.x, visivel.x),
		maxf(_limite_mapa.size.y, visivel.y)
	)

	_centro_fundo = _limite_mapa.get_center()
	_limite_fundo = Rect2(_centro_fundo - alvo / 2.0, alvo)

	var sprite: Sprite2D = $Fundo/Pergaminho

	if sprite.texture == null:
		return

	var tam_tex := sprite.region_rect.size if sprite.region_enabled else sprite.texture.get_size()

	# Escala uniforme "cover", aplicada no nó Fundo.
	var escala := maxf(alvo.x / tam_tex.x, alvo.y / tam_tex.y)

	$Fundo.scale = Vector2.ONE * escala
	_limite_fundo = Rect2(_centro_fundo - tam_tex * escala / 2.0, tam_tex * escala)


func _estilizar_dica() -> void:
	var estilo := StyleBoxFlat.new()

	estilo.bg_color = Color(0.11, 0.14, 0.22, 0.90)
	estilo.border_color = Color(0.85, 0.70, 0.30, 0.85)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(8)
	estilo.content_margin_left = 12
	estilo.content_margin_right = 12
	estilo.content_margin_top = 9
	estilo.content_margin_bottom = 9

	$HUD/DicaArrastar.add_theme_stylebox_override("panel", estilo)

	var texto: Label = $HUD/DicaArrastar/Label

	texto.text = "SEGURE O BOTÃO DIREITO E ARRASTE PARA EXPLORAR\nUSE O SCROLL PARA ZOOM"
	texto.add_theme_font_size_override("font_size", 13)
	texto.add_theme_color_override("font_color", Color(1.0, 0.92, 0.70))


func _centralizar_no_inicio() -> void:
	if Run.mapa.is_empty():
		return

	var no_inicial: NoMapa = _obter_no_inicio()

	var centro_viewport := get_viewport_rect().size / 2.0
	var centro_global := get_viewport().get_canvas_transform().affine_inverse() * centro_viewport
	var centro_local := to_local(centro_global)

	_deslocamento_mapa = centro_local - no_inicial.posicao
	_aplicar_deslocamento()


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

		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_dar_zoom(ZOOM_PASSO, event.position)

		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_dar_zoom(1.0 / ZOOM_PASSO, event.position)

	elif event is InputEventMouseMotion and _arrastando:
		var deslocamento: Vector2 = event.position - _ultima_posicao_mouse

		_deslocamento_mapa += deslocamento
		_ultima_posicao_mouse = event.position

		_aplicar_deslocamento()


func _dar_zoom(fator: float, mouse: Vector2) -> void:
	var cam: Camera2D = $Camera2D

	var zoom_antigo := cam.zoom.x
	var zoom_novo := clampf(zoom_antigo * fator, ZOOM_MIN, ZOOM_MAX)

	if is_equal_approx(zoom_novo, zoom_antigo):
		return

	var meia_tela := get_viewport_rect().size / 2.0

	# Ponto do mapa que está sob o cursor, antes do zoom.
	var ponto := (mouse - meia_tela) / zoom_antigo - _deslocamento_mapa

	cam.zoom = Vector2.ONE * zoom_novo

	# Reposiciona para o mesmo ponto continuar sob o cursor.
	_deslocamento_mapa = (mouse - meia_tela) / zoom_novo - ponto

	_ajustar_fundo()
	_aplicar_deslocamento()


func _desenhar_conexoes() -> void:
	var c: Node2D = $Conexoes

	for no in Run.mapa:
		for v in no.vizinhos:
			if v > no.id:
				var outro: NoMapa = Run.mapa[v]

				var caminho_ativo := (no.visitado and _acessivel(outro)) or (outro.visitado and _acessivel(no))
				var caminho_feito := no.visitado and outro.visitado

				var pontos := _gerar_curva_estrada(
					no.posicao,
					outro.posicao,
					no.id,
					outro.id
				)

				# Contorno escuro da estrada.
				c.draw_polyline(
					pontos,
					Color(0.732, 0.543, 0.379, 0.9),
					10.0,
					true
				)

				# Interior da estrada.
				var cor := Color(0.48, 0.34, 0.19, 0.95)

				if caminho_ativo:
					cor = Color(0.72, 0.53, 0.27, 1.0)
				elif caminho_feito:
					cor = Color(0.59, 0.43, 0.25, 0.95)

				c.draw_polyline(
					pontos,
					cor,
					6.0,
					true
				)


func _draw() -> void:
	# Grade sutil de fundo para dar estética de rede / sistema.
	var cor_grade := Color(1.0, 1.0, 1.0, 0.03)

	draw_set_transform(_deslocamento_mapa)

	for x in range(-1200, 1201, 80):
		draw_line(Vector2(x, -900), Vector2(x, 900), cor_grade, 1.0)

	for y in range(-900, 901, 80):
		draw_line(Vector2(-1200, y), Vector2(1200, y), cor_grade, 1.0)


func _gerar_curva_estrada(
	inicio: Vector2,
	fim: Vector2,
	id_a: int,
	id_b: int
) -> PackedVector2Array:

	var direcao := fim - inicio
	var distancia := direcao.length()
	var perpendicular := Vector2(-direcao.y, direcao.x).normalized()

	# Alterna o sentido das curvas para criar caminhos sinuosos.
	var sinal := 1.0 if (id_a + id_b) % 2 == 0 else -1.0

	var intensidade := minf(distancia * 0.18, 45.0) * sinal

	# Pontos de controle da curva.
	var controle1 := inicio + direcao * 0.33 + perpendicular * intensidade
	var controle2 := inicio + direcao * 0.66 - perpendicular * intensidade

	var pontos := PackedVector2Array()

	# Curva Bézier cúbica.
	for i in range(21):
		var t := float(i) / 20.0
		var u := 1.0 - t

		var ponto := (
			u * u * u * inicio
			+ 3.0 * u * u * t * controle1
			+ 3.0 * u * t * t * controle2
			+ t * t * t * fim
		)

		pontos.append(ponto)

	return pontos


func _estilizar_no(btn: Button, no: NoMapa, liberado: bool) -> void:
	var cor_base: Color = CORES_TIPO.get(no.tipo, Color.SLATE_GRAY)
	var raio_borda := 80

	var estilo := StyleBoxFlat.new()
	estilo.set_corner_radius_all(raio_borda)
	estilo.set_border_width_all(4 if liberado else 2)

	# Interior bege, inspirado em pergaminho.
	estilo.bg_color = Color(0.78, 0.69, 0.53, 0.98)

	# Mantém a cor de cada tipo na borda.
	estilo.border_color = cor_base if liberado else cor_base.darkened(0.60)

	if liberado:
		estilo.shadow_color = Color(0.85, 0.65, 0.30, 0.35)
		estilo.shadow_size = 10
		btn.add_theme_color_override("font_color", Color(0.25, 0.19, 0.12))
	else:
		btn.add_theme_color_override(
			"font_disabled_color",
			Color(0.35, 0.29, 0.21, 0.55)
		)

	var estilo_hover := estilo.duplicate()
	estilo_hover.bg_color = Color(0.91, 0.81, 0.64, 1.0)
	estilo_hover.border_color = Color(1.0, 0.82, 0.40)
	estilo_hover.shadow_size = 14

	var estilo_disabled := StyleBoxFlat.new()
	estilo_disabled.set_corner_radius_all(raio_borda)
	estilo_disabled.set_border_width_all(2)
	if no.visitado:
		estilo_disabled.bg_color = Color(0.20, 0.18, 0.15, 0.55)
		estilo_disabled.border_color = cor_base.darkened(0.68) * Color(1, 1, 1, 0.55)
	else:
		estilo_disabled.bg_color = Color(0.26, 0.23, 0.19, 0.65)
		estilo_disabled.border_color = cor_base.darkened(0.55) * Color(1, 1, 1, 0.65)

	btn.add_theme_stylebox_override("normal", estilo)
	btn.add_theme_stylebox_override("hover", estilo_hover)
	btn.add_theme_stylebox_override("pressed", estilo)
	btn.add_theme_stylebox_override("disabled", estilo_disabled)

	btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER

	btn.add_theme_font_size_override(
		"font_size",
		38 if no.tipo == NoMapa.Tipo.BOSS else 32
	)


func _animar_pulso(btn: Button) -> void:
	var tw := create_tween().set_loops()

	tw.tween_property(btn, "scale", Vector2(1.07, 1.07), 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _estilizar_hud() -> void:
	var lbl: Label = $HUD/LabelDinheiro

	lbl.position = Vector2(24, 20)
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
		NoMapa.Tipo.INICIO: "Início",
		NoMapa.Tipo.FACIL: "Fácil",
		NoMapa.Tipo.MEDIO: "Médio",
		NoMapa.Tipo.DIFICIL: "Difícil",
		NoMapa.Tipo.LOJA: "Loja",
		NoMapa.Tipo.BOSS: "BOSS",
		NoMapa.Tipo.RELIQUIA: "Relíquia",
	}[t]


func _estilizar_modal_reliquia(dialogo: AcceptDialog) -> void:
	var estilo_modal := StyleBoxFlat.new()
	estilo_modal.bg_color = Color(0.08, 0.10, 0.16, 0.97)
	estilo_modal.border_color = Color(0.85, 0.70, 0.30, 0.90)
	estilo_modal.set_border_width_all(2)
	estilo_modal.set_corner_radius_all(10)
	estilo_modal.content_margin_left = 18
	estilo_modal.content_margin_right = 18
	estilo_modal.content_margin_top = 14
	estilo_modal.content_margin_bottom = 14

	var estilo_btn := StyleBoxFlat.new()
	estilo_btn.bg_color = Color(0.18, 0.24, 0.36, 0.95)
	estilo_btn.border_color = Color(0.85, 0.70, 0.30, 0.85)
	estilo_btn.set_border_width_all(2)
	estilo_btn.set_corner_radius_all(6)
	estilo_btn.content_margin_left = 16
	estilo_btn.content_margin_right = 16
	estilo_btn.content_margin_top = 6
	estilo_btn.content_margin_bottom = 6

	var estilo_btn_hover := estilo_btn.duplicate()
	estilo_btn_hover.bg_color = Color(0.28, 0.36, 0.52, 1.0)
	estilo_btn_hover.border_color = Color(1.0, 0.85, 0.45, 1.0)

	dialogo.add_theme_stylebox_override("panel", estilo_modal)
	dialogo.add_theme_color_override("font_color", Color(0.95, 0.92, 0.84))
	dialogo.add_theme_color_override("title_color", Color(1.0, 0.85, 0.42))

	var btn_ok := dialogo.get_ok_button()
	if is_instance_valid(btn_ok):
		btn_ok.add_theme_stylebox_override("normal", estilo_btn)
		btn_ok.add_theme_stylebox_override("hover", estilo_btn_hover)
		btn_ok.add_theme_stylebox_override("pressed", estilo_btn)
		btn_ok.add_theme_color_override("font_color", Color(1.0, 0.92, 0.65))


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
	_estilizar_modal_reliquia(dialogo)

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
		dialogo_em_andamento = gerenciador_dialogos.iniciar_dialogo(
			ato_atual,
			GerenciadorDialogos.Momento.ANTES_BOSS
		)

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
	dialogo_em_andamento = gerenciador_dialogos.iniciar_dialogo(
		ato_atual,
		GerenciadorDialogos.Momento.ABERTURA
	)

	return dialogo_em_andamento


func _iniciar_dialogo_encerramento() -> bool:
	dialogo_em_andamento = gerenciador_dialogos.iniciar_dialogo(
		ato_atual,
		GerenciadorDialogos.Momento.ENCERRAMENTO
	)

	if not dialogo_em_andamento:
		_ao_concluir_dialogo()
		return false

	return true
