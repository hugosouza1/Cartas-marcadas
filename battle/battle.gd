class_name Battle
extends Control

@export var cena_carta: PackedScene
@export var cena_inimigo: PackedScene   # enemy.tscn (script enemy.gd / Entity) - usada para inimigos e jogador
@export var cena_lista: PackedScene
@export var cena_spell_view: PackedScene
@export var cena_joker: PackedScene = preload("res://jokers/joker.tscn")

@onready var _jokers: GridContainer = $BarraLateral/JokerContainer
@onready var _cartas: HBoxContainer = $GameContainer/DeckCard
@onready var _inimigos: EnemyContainer = $GameContainer/InimigosContainer
@onready var _area_estrutura: Control = $GameContainer/AreaEstrutura
@onready var _area_spell: Control = $GameContainer/SpellView
@onready var _area_jogador: CenterContainer = $BarraLateral/HeroiContainer
@onready var _tela_fim: Control = $TelaFim
@onready var _imagem_fim: TextureRect = $TelaFim/Imagem
@onready var _jogar_btn: Button = $BarraLateral/BotoesAcoes/Jogar
@onready var _descartar_btn: Button = $BarraLateral/BotoesAcoes/Descartar
@onready var Vida

var _ultimo_controle_hover: Control = null

const PASTA_INIMIGOS := "res://battle/enemy/dados/"
const JokerUIHelper = preload("res://jokers/joker_ui.gd")

@export var textura_jogador: Texture2D
@export var textura_vitoria: Texture2D
@export var textura_derrota: Texture2D

var _terminou := false
var _venceu := false
var _resolvendo := false   # impede nova jogada enquanto espera o clique no alvo
var _jogador: Entity

const TAM_MAO := 8
const MODULO_BASE := 13

var _baralho: Array[CardData] = []
var _selecionadas: Array[CardData] = []

var _maos_jogadas := 0
var _turnos_sem_ataque := 0

var _estrutura_atual: StringName = &"lista"
var _view_atual: Node = null

var _sorted: String = "value"

const NOMES_NAIPE := {
	CardData.Naipe.FOGO: &"fogo",
	CardData.Naipe.GELO: &"gelo",
	CardData.Naipe.RAIO: &"raio",
	CardData.Naipe.VENTO: &"vento",
}

var _spell: Spell
var _spell_view: SpellView

func _ready() -> void:
	Run.iniciar_fase()

	if Run.dinheiro == 0:
		Run.dinheiro = 0
		
	#if Run.slots.is_empty():
		#Run.equipar(JokersDB.get_joker(&"zero_absoluto"))
		#Run.equipar(JokersDB.get_joker(&"ciclone"))
		#Run.equipar(JokersDB.get_joker(&"overclock_nucleo"))
		#Run.equipar(JokersDB.get_joker(&"colisao_enderecamento"))
		#Run.equipar(JokersDB.get_joker(&"memory_leak"))

	_montar_barra_jokers()

	var p: Dictionary = Run.params_batalha
	if p.is_empty():  # permite rodar a batalha direto com F6
		p = {"vida_inimigo": 30, "inimigos": 3, "recompensa": 10}

	_baralho = _criar_baralho()
	_baralho.shuffle()
	_comprar(TAM_MAO)

	_jogador = cena_inimigo.instantiate() as Entity
	_area_jogador.add_child(_jogador)
	_jogador.configurar(
		"Jogador",
		Run.vida_maxima_jogador(),
		textura_jogador
	)

	if Run.vida_atual >= 0:
		_jogador.definir_vida_atual(Run.vida_atual)
	else:
		Run.registrar_vida_jogador(_jogador._vida)
	_jogador.definir_intencao("")
	_jogador.morreu.connect(_ao_jogador_morrer)

	$TelaFim/BtnReiniciar.pressed.connect(_ao_apertar_fim)

	if _jogar_btn:
		_jogar_btn.pressed.connect(_ao_apertar_jogar)
		
	if _descartar_btn:
		_descartar_btn.pressed.connect(_ao_apertar_descartar)

	_spell = Spell.new()
	_criar_spell_view()
	criar_spell_ui()
	_instanciar_inimigos(p)

	$BarraLateral/BotoesEstruturas/btnLista.pressed.connect(func(): _mudar_estrutura(&"lista"))
	$BarraLateral/BotoesEstruturas/btnHash.pressed.connect(func(): _mudar_estrutura(&"hash"))
	$GameContainer/BotoesSort/SortSuitButton.pressed.connect(_on_sort_suit_pressed)
	$GameContainer/BotoesSort/SortValueButton.pressed.connect(_on_sort_value_pressed)

	_aplicar_estilo_ui()
	_mudar_estrutura(&"lista")

func _process(_delta: float) -> void:
	var controle := get_viewport().gui_get_hovered_control()

	if controle != _ultimo_controle_hover:
		_ultimo_controle_hover = controle

		if controle != null:
			print("Mouse sobre: ", controle.get_path())
			print("Retângulo: ", controle.get_global_rect())
		else:
			print("Mouse fora dos controles.")

func _carregar_inimigos() -> Array[EnemyData]:
	var candidatos: Array[EnemyData] = []

	var ato_atual := int(Run.ato_atual)
	var ato_anterior := ato_atual - 1

	var dir := DirAccess.open(PASTA_INIMIGOS)

	if dir == null:
		push_error("Não foi possível abrir: " + PASTA_INIMIGOS)
		return candidatos

	dir.list_dir_begin()

	var arquivo := dir.get_next()

	while arquivo != "":
		if not dir.current_is_dir() and arquivo.ends_with(".tres"):
			var caminho := PASTA_INIMIGOS + arquivo
			var dados := load(caminho) as EnemyData

			if dados != null:
				var origem := int(dados.ato)

				# Inimigos de qualquer ato anterior podem reaparecer.
				var ato_permitido := origem <= ato_atual

				if dados.pontos > 0 and ato_permitido:
					candidatos.append(dados)

		arquivo = dir.get_next()

	dir.list_dir_end()

	return candidatos

func _instanciar_inimigos(p: Dictionary) -> void:
	var tipo_sala := Run.tipo_batalha

	if tipo_sala == NoMapa.Tipo.INICIO:
		tipo_sala = NoMapa.Tipo.FACIL

	var candidatos: Array[EnemyData] = []

	if tipo_sala == NoMapa.Tipo.BOSS:
		var chefe := _carregar_chefe_do_ato()

		if chefe != null:
			candidatos.append(chefe)
	else:
		candidatos = _carregar_inimigos()

	if candidatos.is_empty():
		push_error("Nenhum inimigo cadastrado para a sala: %s" % tipo_sala)
		return

	var composicao: Array[EnemyData]

	if tipo_sala == NoMapa.Tipo.BOSS:
		composicao = candidatos
	else:
		var orcamento := _gerar_orcamento(tipo_sala)
		composicao = _gerar_composicao(candidatos, orcamento)

	for escolhido in composicao:
		var e := cena_inimigo.instantiate() as Entity

		if not _inimigos.adicionar_inimigo(e):
			e.queue_free()
			push_warning("Limite de slots de inimigos atingido.")
			break

		e.configurar_com_dados(escolhido)
		_aplicar_recorte_tronco(e, 0.55)

		# A força base vem do próprio inimigo e do custo em pontos.
		# A escala de loop continua sendo aplicada separadamente.
		e.escalar(Run.escala_inimigos())

		e.morreu.connect(_ao_inimigo_morrer)

		Run.dbg(
			"Inimigo criado: %s | Vida: %d | Ataque: %d" %
			[escolhido.nome, escolhido.vida_max, escolhido.ataque]
		)

func _gerar_orcamento(tipo_sala: NoMapa.Tipo) -> int:
	var base: int

	match tipo_sala:
		NoMapa.Tipo.FACIL:
			base = 3
		NoMapa.Tipo.MEDIO:
			base = 6
		NoMapa.Tipo.DIFICIL:
			base = 9
		_:
			return 0

	var mod_ato: int

	match Run.ato_atual:
		Run.Ato.ATO_1:
			mod_ato = 1
		Run.Ato.ATO_2:
			mod_ato = 2
		Run.Ato.ATO_3:
			mod_ato = 3
		_:
			mod_ato = 1

	var variacao := randf_range(1.0, 1.5)

	return ceili(base * mod_ato * variacao)

func _gerar_composicao(
	candidatos: Array[EnemyData],
	orcamento: int
) -> Array[EnemyData]:

	var resultado: Array[EnemyData] = []
	var ato_atual := int(Run.ato_atual)
	candidatos = candidatos.filter(func(inimigo): return inimigo.pontos > 0)

	# Prioriza um inimigo do ato atual.
	if candidatos.is_empty():
		push_error("Não existem inimigos disponíveis para a composição.")
		return resultado

	# Só considera inimigos que caibam no orçamento da sala.
	candidatos = candidatos.filter(func(inimigo): return inimigo.pontos <= orcamento)
	if candidatos.is_empty():
		push_warning("Nenhum inimigo cabe no orçamento de %d pontos." % orcamento)
		return resultado

	# Garante pelo menos um inimigo, favorecendo o ato atual.
	var garantido := _sortear_inimigo_ponderado(candidatos, ato_atual)
	resultado.append(garantido)

	var pontos_restantes := orcamento - garantido.pontos

	# Permite repetir inimigos enquanto houver orçamento.
	while pontos_restantes > 0 and resultado.size() < EnemyContainer.MAX_INIMIGOS:
		var possiveis: Array[EnemyData] = []

		for inimigo in candidatos:
			if inimigo.pontos > 0 and inimigo.pontos <= pontos_restantes:
				possiveis.append(inimigo)

		if possiveis.is_empty():
			break

		var escolhido := _sortear_inimigo_ponderado(possiveis, ato_atual)

		resultado.append(escolhido)
		pontos_restantes -= escolhido.pontos

	print("Orçamento: %d | Gasto: %d | Restante: %d" % [
		orcamento,
		orcamento - pontos_restantes,
		pontos_restantes
	])

	return resultado

# Peso 6 para o ato atual, 2 para o anterior e 1 para atos ainda mais antigos.
# Assim, inimigos antigos continuam aparecendo, mas são menos frequentes.
func _sortear_inimigo_ponderado(
	candidatos: Array[EnemyData],
	ato_atual: int
) -> EnemyData:
	var peso_total := 0

	for inimigo in candidatos:
		var diferenca := ato_atual - int(inimigo.ato)
		peso_total += _peso_inimigo(diferenca)

	var sorteio := randi_range(1, peso_total)

	for inimigo in candidatos:
		var diferenca := ato_atual - int(inimigo.ato)
		sorteio -= _peso_inimigo(diferenca)
		if sorteio <= 0:
			return inimigo

	return candidatos.back()


func _peso_inimigo(diferenca_atos: int) -> int:
	if diferenca_atos <= 0:
		return 6
	if diferenca_atos == 1:
		return 2
	return 1


func _carregar_chefe_do_ato() -> EnemyData:
	var caminho: String

	match Run.ato_atual:
		Run.Ato.ATO_1:
			caminho = PASTA_INIMIGOS + "hidra.tres"

		Run.Ato.ATO_2:
			caminho = PASTA_INIMIGOS + "demeter.tres"

		Run.Ato.ATO_3:
			caminho = PASTA_INIMIGOS + "zeus.tres"

		_:
			push_error("Ato desconhecido ao selecionar chefe.")
			return null

	var chefe := load(caminho) as EnemyData

	if chefe == null:
		push_error("Não foi possível carregar: " + caminho)
		return null

	return chefe
		
func _aplicar_recorte_tronco(entidade: Control, altura_fator: float = 0.55) -> void:
	var fator := clampf(altura_fator, 0.1, 1.0)
	var rect := entidade.find_child("Imagem", true, false) as TextureRect

	if rect == null:
		for child in _coletar_nos_visuais(entidade):
			if child is TextureRect:
				rect = child as TextureRect
				break

	if rect == null or rect.texture == null:
		return

	var base_tex: Texture2D = rect.texture
	if base_tex is AtlasTexture:
		base_tex = (base_tex as AtlasTexture).atlas
	if base_tex == null:
		return

	var tex_size := base_tex.get_size()
	var h := float(roundi(tex_size.y * fator))
	var atlas := AtlasTexture.new()
	atlas.atlas = base_tex
	atlas.region = Rect2(0.0, 0.0, tex_size.x, h)

	rect.texture = atlas
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _coletar_nos_visuais(raiz: Node) -> Array[Node]:
	var resultado: Array[Node] = []
	for filho in raiz.get_children():
		resultado.append(filho)
		resultado.append_array(_coletar_nos_visuais(filho))
	return resultado

func _mudar_estrutura(nova_estrutura: StringName) -> void:
	if _estrutura_atual == nova_estrutura and _view_atual != null:
		return

	_estrutura_atual = nova_estrutura
	_atualizar_destaque_estrutura()

	if is_instance_valid(_view_atual):
		_view_atual.queue_free()
		_view_atual = null

	if _estrutura_atual == &"lista":
		_view_atual = cena_lista.instantiate()
		if _view_atual.has_signal("concluida"):
			_view_atual.concluida.connect(_ao_confirmar_lista)

	elif _estrutura_atual == &"hash":
		_view_atual = preload("res://structure/hash/hash_view.tscn").instantiate()
		if _view_atual.has_signal("concluida"):
			_view_atual.concluida.connect(_ao_confirmar_hash)

	if is_instance_valid(_view_atual):
		_area_estrutura.add_child(_view_atual)
		_view_atual.z_index = 5
		_atualizar_view_estrutura()
		_atualizar_spell()

func _atualizar_view_estrutura() -> void:
	if not is_instance_valid(_view_atual):
		return

	if _estrutura_atual == &"lista":
		if _view_atual.has_method("_abrir"):
			_view_atual._abrir(_selecionadas)
	elif _estrutura_atual == &"hash":
		if _view_atual.has_method("_abrir"):
			_view_atual._abrir(Run.modulo(MODULO_BASE), _selecionadas)

func _ao_confirmar_lista(arranjo: Array) -> void:
	if _terminou or _resolvendo or arranjo.is_empty():
		return

	var selecionadas: Array[CardData] = []
	selecionadas.assign(arranjo)

	# Recalcula a estrutura usando exatamente o arranjo confirmado.
	var resultado := ListaEncadeada.calcular(selecionadas)
	var cartas_validas: Array[CardData] = []
	cartas_validas.assign(resultado.get("cartas_validas", []))

	if cartas_validas.is_empty():
		return

	var usadas: Array[CardData] = []
	usadas.assign(arranjo)

	_resolvendo = true
	_spell.update(self, cartas_validas, _somar_valores(cartas_validas))
	_atualizar_spell_view()

	await _resolver_jogada(usadas, &"lista", cartas_validas)
	_finalizar_jogada(usadas)


func _ao_confirmar_hash(arranjo_hash: Dictionary) -> void:
	if _terminou or _resolvendo or arranjo_hash.is_empty():
		return

	var usadas: Array[CardData] = []
	for chave in arranjo_hash:
		usadas.append_array(arranjo_hash[chave])

	if usadas.is_empty():
		return

	# Recalcula a estrutura usando exatamente o hash confirmado.
	var resultado := HashCalc.calcular(arranjo_hash)
	var cartas_validas: Array[CardData] = []
	cartas_validas.assign(resultado.get("cartas_validas", []))

	if cartas_validas.is_empty():
		return

	_resolvendo = true
	_spell.update(self, cartas_validas, _somar_valores(cartas_validas))
	_atualizar_spell_view()

	await _resolver_jogada(usadas, &"hash", cartas_validas)
	_finalizar_jogada(usadas)

func _finalizar_jogada(usadas: Array[CardData], passar_turno: bool = true) -> void:
	for c in _cartas.get_children():
		if c.dados in usadas:
			_cartas.remove_child(c)
			c.queue_free()

	var qtd := usadas.size()
	_selecionadas.clear()
	_atualizar_view_estrutura()
	_atualizar_spell()
	_comprar(qtd)
	
	
	if _cartas.get_children().is_empty() && _baralho.is_empty():
		_mostrar_fim(textura_derrota, false)
	
	if passar_turno:
		await _turno_inimigos()
	_resolvendo = false

func _ao_alternar_carta(carta: Control, marcada: bool) -> void:
	if marcada:
		_selecionadas.append(carta.dados)
	else:
		_selecionadas.erase(carta.dados)

	_atualizar_view_estrutura()
	_atualizar_spell()

func _atualizar_spell() -> void:
	if _selecionadas.is_empty() or not is_instance_valid(_view_atual):
		_spell.reset()
		_atualizar_spell_view()
		return

	var resultado: Dictionary

	match _estrutura_atual:
		&"lista":
			resultado = ListaEncadeada.calcular(_selecionadas)

		&"hash":
			var arranjo: Dictionary = _view_atual._obter_arranjo()
			resultado = HashCalc.calcular(arranjo)

	var cartas_validas: Array[CardData] = []
	cartas_validas.assign(resultado.get("cartas_validas", []))

	# A estrutura apenas escolhe as cartas válidas. Não concede dano extra.
	var dano_base := _somar_valores(cartas_validas)

	_spell.update(self, cartas_validas, dano_base)
	_atualizar_spell_view()


func _valor_dano_carta(carta: CardData) -> int:
	if carta == null:
		return 0
	if carta.valor == 1:
		return 15
	return carta.valor


func _somar_valores(cartas: Array[CardData]) -> int:
	var total := 0
	for carta in cartas:
		total += _valor_dano_carta(carta)
	return total

func _criar_spell_view() -> void:
	_spell_view = cena_spell_view.instantiate() as SpellView

	_spell_view.cast_pressed.connect(_ao_apertar_jogar)

	_area_spell.add_child(_spell_view)
	_atualizar_spell_view()

func _atualizar_spell_view() -> void:
	if _spell_view == null:
		return

	_spell_view.atualizar(_spell.getPreview())

func _ao_inimigo_morrer(e: Entity) -> void:
	e.queue_free()
	if _inimigos.obter_inimigos().is_empty():
		_mostrar_fim(textura_vitoria, true)

func _ao_jogador_morrer(_e: Entity = null) -> void:
	_mostrar_fim(textura_derrota, false)

func _mostrar_fim(textura: Texture2D, venceu: bool) -> void:
	if _terminou:
		return
	_terminou = true
	_venceu = venceu
	_imagem_fim.texture = textura

	var era_boss := Run.tipo_batalha == NoMapa.Tipo.BOSS
	if venceu:
		$TelaFim/BtnReiniciar.text = "Próximo loop (+15%)" if era_boss else "Continuar"
	else:
		$TelaFim/BtnReiniciar.text = "Voltar ao início (pontuação: %d)" % Run.loop

	_tela_fim.visible = true

func _ao_apertar_fim() -> void:
	var era_boss := Run.tipo_batalha == NoMapa.Tipo.BOSS

	if _venceu and era_boss:
		Run.fim_boss()
		return

	if not _venceu:
		Run.encerrar_sequencia()

	Run.fim_batalha(_venceu, _maos_jogadas)
	
func _ao_apertar_jogar() -> void:
	print("1 - Entrou no jogar")

	if _terminou or _resolvendo or _selecionadas.is_empty():
		print("2 - Retornou pela condição inicial")
		return

	print("Cartas válidas: ", _spell.cartas_validas.size())
	print("Estrutura: ", _estrutura_atual)

	match _estrutura_atual:
		&"lista":
			var arranjo = _selecionadas.duplicate()
			print("3 - Chamando confirmar lista")
			await _ao_confirmar_lista(arranjo)

		&"hash":
			var arranjo = _view_atual._obter_arranjo()
			print("3 - Chamando confirmar hash")
			await _ao_confirmar_hash(arranjo)

func _ao_apertar_descartar() -> void:
	if _terminou or _resolvendo or _selecionadas.is_empty():
		return
	_finalizar_jogada(_selecionadas, false);

func _on_sort_suit_pressed() -> void:
	_sorted = "suit"
	_sort_hand(func(a, b):
		if a.dados.naipe != b.dados.naipe:
			return a.dados.naipe < b.dados.naipe
		return a.dados.valor < b.dados.valor
	)

func _on_sort_value_pressed() -> void:
	_sorted = "value"
	_sort_hand(func(a, b):
		if a.dados.valor != b.dados.valor:
			return a.dados.valor < b.dados.valor
		return a.dados.naipe < b.dados.naipe
	)

func _sort_hand(compare: Callable) -> void:
	var cards := _cartas.get_children()
	cards.sort_custom(compare)
	for i in cards.size():
		_cartas.move_child(cards[i], i)

func _comprar(qtd: int) -> void:
	for i in qtd:
		if _baralho.is_empty():
			return

		var d: CardData = _baralho.pop_back()
		var c = cena_carta.instantiate()
		_cartas.add_child(c)
		c.configurar(d)
		c.alternada.connect(_ao_alternar_carta)

	if _sorted == "value":
		_on_sort_value_pressed()
	elif _sorted == "suit":
		_on_sort_suit_pressed()

func _criar_baralho() -> Array[CardData]:
	var b: Array[CardData] = []
	for naipe in CardData.Naipe.values():
		for valor in range(1, 14):
			var d := CardData.new()
			d.valor = valor
			d.naipe = naipe
			b.append(d)
	for c in Run.cartas_extras:
		b.append(c.duplicate())   # duplicate: a batalha não altera o original
	return b

func _resolver_jogada(
	usadas: Array[CardData],
	estrutura: StringName,
	cartas_validas: Array[CardData]
) -> void:
	_maos_jogadas += 1

	var valores: Array[int] = []
	for carta in cartas_validas:
		valores.append(_valor_dano_carta(carta))

	var ctx := {
		"batalha": self,
		"jogador": _jogador,
		"estrutura": estrutura,
		"valores": valores,
		"mao_restante": _mao_restante(usadas),
		"maos_jogadas": _maos_jogadas,
		"eh_chefe": Run.tipo_batalha == NoMapa.Tipo.BOSS,
		"status": [],
	}

	Run.jogou_mao(ctx)

	var poder := int(round(Run.dano_bruto(_spell.poder_base, ctx)))
	ctx["dano_bruto"] = poder

	_spell.recalcular_dano(poder)
	await _spell.cast(self, ctx)

	_aplicar_status(ctx["status"])

	for e in _inimigos.obter_inimigos():
		if e.comportamento:
			ctx["inimigo"] = e
			e.comportamento.ao_fim_jogada_jogador(e, ctx)

	_turnos_sem_ataque += ctx.get("turnos_sem_ataque", 0)

func obter_alvo() -> EnemySlot:
	return await _inimigos.obter_alvo()

func aplicar_dano(alvo: Entity, tipo: CardData.Naipe, quantidade: int, ctx: Dictionary = {}) -> void:
	if not is_instance_valid(alvo):
		return

	var mapa_tipo := {
		CardData.Naipe.FOGO: Entity.TipoDano.FOGO,
		CardData.Naipe.GELO: Entity.TipoDano.GELO,
		CardData.Naipe.VENTO: Entity.TipoDano.VENTO,
		CardData.Naipe.RAIO: Entity.TipoDano.RAIO,
	}

	var tipo_dano: Entity.TipoDano = mapa_tipo.get(tipo, Entity.TipoDano.FISICO)

	# Anima o jogador quando o dano é direcionado a um inimigo.
	if alvo != _jogador and not ctx.get("sem_animacao", false):
		if is_instance_valid(_jogador):
			_jogador.animar_ataque_contra(alvo)

	if alvo != _jogador:
		quantidade = int(round(quantidade * Run.multiplicador_dano))
		
	alvo.receber_dano(
		Entity.DamageInfo.new(tipo_dano, maxi(quantidade, 0)),
		ctx
	)

func aplicar_queimadura(alvo: Entity, quantidade: int, turnos: int = 3) -> void:
	if is_instance_valid(alvo):
		alvo.adicionar_queimadura(quantidade, turnos)

func aplicar_armadura(alvo: Entity, quantidade: int) -> void:
	if is_instance_valid(alvo):
		alvo.adicionar_armadura(quantidade)

func aplicar_congelamento(alvo: Entity, turnos: int = 1) -> void:
	if is_instance_valid(alvo):
		alvo.congelar(turnos)

func aplicar_atraso(alvo: Entity, rodadas: int = 1) -> void:
	if is_instance_valid(alvo):
		alvo.atrasar_ataque(rodadas)

func aplicar_enfraquecimento(alvo: Entity, fator: float = 0.5) -> void:
	if is_instance_valid(alvo):
		alvo.enfraquecer_proximo_ataque(fator)

func _mao_restante(usadas: Array) -> Array:
	return _cartas.get_children().filter(func(c): return not (c.dados in usadas))

func _naipe_puro(cartas: Array) -> StringName:
	if cartas.size() < 3:
		return &""
	var n = cartas[0].naipe
	for c in cartas:
		if c.naipe != n:
			return &""
	var nome = NOMES_NAIPE.get(n, &"")
	if nome == &"":
		Run.dbg("naipe %s não está no NOMES_NAIPE" % n)
	return nome

func _montar_barra_jokers() -> void:
	for f in _jokers.get_children():
		f.queue_free()
	for j in Run.slots:
		if j is JokerData:
			_jokers.add_child(_criar_joker_ui(j))

func _criar_joker_ui(j: JokerData) -> Control:
	return JokerUIHelper.criar_slot(j, cena_joker, JokerUIHelper.TAM_PADRAO)

func criar_spell_ui() -> void:
	var painel: PanelContainer = _spell_view
	if not is_instance_valid(painel):
		return

	# Remove camada artificial caso tenha sido adicionada antes
	var visual_antigo := painel.get_node_or_null("Margem/Conteudo/GraphView/VisualGrafo")
	if is_instance_valid(visual_antigo):
		visual_antigo.queue_free()

	painel.position = Vector2(1010, 120)
	painel.size = Vector2(280, 440)
	painel.custom_minimum_size = Vector2(280, 420)

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.07, 0.09, 0.15, 0.96)
	estilo.border_color = Color(0.75, 0.62, 0.35, 0.95)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(10)
	estilo.content_margin_left = 12
	estilo.content_margin_right = 12
	estilo.content_margin_top = 12
	estilo.content_margin_bottom = 12
	painel.add_theme_stylebox_override("panel", estilo)

	var margem: MarginContainer = painel.get_node("Margem")
	margem.add_theme_constant_override("margin_left", 6)
	margem.add_theme_constant_override("margin_right", 6)
	margem.add_theme_constant_override("margin_top", 6)
	margem.add_theme_constant_override("margin_bottom", 6)

	var conteudo: VBoxContainer = margem.get_node("Conteudo")
	conteudo.add_theme_constant_override("separation", 6)

	var labels: Array[Label] = [
		conteudo.get_node("Elemento"),
		conteudo.get_node("DanoBase"),
		conteudo.get_node("Multiplicador"),
		conteudo.get_node("Dano"),
		conteudo.get_node("NumAcertos"),
		conteudo.get_node("Armadura"),
		conteudo.get_node("Queimadura"),
	]

	for lbl in labels:
		if is_instance_valid(lbl):
			lbl.add_theme_color_override("font_color", Color(0.90, 0.93, 1.0))
			lbl.add_theme_font_size_override("font_size", 13)

	var elemento: Label = conteudo.get_node("Elemento")
	if is_instance_valid(elemento):
		elemento.add_theme_color_override("font_color", Color(1.0, 0.82, 0.42))
		elemento.add_theme_font_size_override("font_size", 16)

	var dano_base: Label = conteudo.get_node("DanoBase")
	if is_instance_valid(dano_base):
		dano_base.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
		dano_base.add_theme_font_size_override("font_size", 15)

	for nome in ["HSeparator", "HSeparator2"]:
		var separador: HSeparator = conteudo.get_node_or_null(nome)
		if is_instance_valid(separador):
			var linha := StyleBoxLine.new()
			linha.color = Color(0.75, 0.62, 0.35, 0.55)
			linha.thickness = 2
			separador.add_theme_constant_override("separation", 6)
			separador.add_theme_stylebox_override("separator", linha)

	var grafo: Control = conteudo.get_node_or_null("GraphView")
	if is_instance_valid(grafo):
		grafo.custom_minimum_size = Vector2(0, 180)
		grafo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grafo.size_flags_vertical = Control.SIZE_EXPAND_FILL

func _aplicar_status(pedidos: Array) -> void:
	for p in pedidos:
		Run.dbg("aplicando %s em %s" % [p["tipo"], p["alvo"]])
		var e = p["alvo"]
		if not is_instance_valid(e) or not _inimigos.obter_inimigos().has(e):
			continue
		var d: Dictionary = p["dados"]
		match p["tipo"]:
			&"congelar":
				e.congelar(d.get("turnos", 1))
			&"atrasar":
				e.atrasar_ataque(d.get("rodadas", 1))
			&"enfraquecer":
				e.enfraquecer_proximo_ataque(0.5)
			&"queimar":
				e.queimar(d.get("dano", 5), d.get("turnos", 3))

func _aplicar_queimaduras() -> void:
	for e in _inimigos.obter_inimigos():
		if e.status.queima_turnos > 0:
			e.status.queima_turnos -= 1
			aplicar_dano(e, CardData.Naipe.FOGO, e.status.queima_dano, {"sem_animacao": true} )

func _turno_inimigos() -> void:
	if _terminou:
		return

	_aplicar_queimaduras()

	if _terminou:
		return

	if _turnos_sem_ataque > 0:
		Run.dbg("rodada pulada (sem ataque), restam %d" % _turnos_sem_ataque)
		_turnos_sem_ataque -= 1
		return

	var ctx := {
		"batalha": self,
		"jogador": _jogador,
		"eh_chefe": Run.tipo_batalha == NoMapa.Tipo.BOSS,
	}
	if not Run.inimigo_pode_atacar(ctx):
		_turnos_sem_ataque = ctx.get("turnos_seguidos", 1) - 1
		return

	for e in _inimigos.obter_inimigos():
		var st: Dictionary = e.status
		Run.dbg("%s status: %s" % [e.name, st])

		if st.congelado > 0:
			Run.dbg("%s congelado, não ataca" % e.name)
			st.congelado -= 1
			continue

		if st.atraso > 0:
			st.atraso -= 1
			continue

		if e.comportamento and not await e.comportamento.ao_agir(e, _jogador, ctx):
			continue

		var dano: int = e.ataque
		if st.fraco:
			dano = int(dano * st.fator_fraco)
			st.fraco = false

		Run.dbg("%s ataca o jogador com %d" % [e.name, dano])
		e.animar_ataque_contra(_jogador)

		await get_tree().create_timer(0.12).timeout

		aplicar_dano(_jogador, CardData.Naipe.FOGO, dano)

		await get_tree().create_timer(0.20).timeout

	# A armadura do jogador dura só até o fim do turno dos inimigos.
	_jogador.zerar_armadura()

func _criar_estilo_botao(
	bg: Color,
	borda: Color,
	largura_borda: int = 2,
	raio: int = 6,
	pad_x: int = 12,
	pad_y: int = 6
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = borda
	sb.set_border_width_all(largura_borda)
	sb.set_corner_radius_all(raio)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb

func _aplicar_estilo_grupo_botoes(
	botoes: Array[Button],
	normal: StyleBoxFlat,
	hover: StyleBoxFlat,
	pressed: StyleBoxFlat,
	cor_texto: Color = Color(0.95, 0.97, 1.0)
) -> void:
	for btn in botoes:
		if not is_instance_valid(btn):
			continue
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_stylebox_override("normal", normal)
		btn.add_theme_stylebox_override("hover", hover)
		btn.add_theme_stylebox_override("pressed", pressed)
		btn.add_theme_color_override("font_color", cor_texto)
		btn.add_theme_color_override("font_hover_color", Color.WHITE)
		btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.58, 0.65))

func _aplicar_estilo_ui() -> void:
	# 1. Botões de estrutura (Lista / Hash)
	var est_normal := _criar_estilo_botao(
		Color(0.12, 0.16, 0.24, 0.90),
		Color(0.45, 0.62, 0.85, 0.70),
		2, 6, 12, 6
	)
	var est_hover := _criar_estilo_botao(
		Color(0.20, 0.28, 0.42, 0.96),
		Color(0.75, 0.88, 1.0, 1.0),
		2, 6, 12, 6
	)
	var est_pressed := _criar_estilo_botao(
		Color(0.08, 0.11, 0.18, 1.0),
		Color(0.45, 0.62, 0.85, 0.90),
		2, 6, 12, 6
	)

	var btns_estrutura: Array[Button] = [
		$BarraLateral/BotoesEstruturas/btnLista,
		$BarraLateral/BotoesEstruturas/btnHash,
	]
	_aplicar_estilo_grupo_botoes(btns_estrutura, est_normal, est_hover, est_pressed)

	# 2. Botões de ordenação (Naipe / Valor) - mais discretos
	var sort_normal := _criar_estilo_botao(
		Color(0.10, 0.12, 0.18, 0.82),
		Color(0.32, 0.40, 0.54, 0.65),
		1, 5, 10, 4
	)
	var sort_hover := _criar_estilo_botao(
		Color(0.16, 0.21, 0.31, 0.95),
		Color(0.60, 0.74, 0.92, 0.90),
		1, 5, 10, 4
	)
	var sort_pressed := _criar_estilo_botao(
		Color(0.07, 0.09, 0.14, 1.0),
		Color(0.32, 0.40, 0.54, 0.85),
		1, 5, 10, 4
	)

	var btns_sort: Array[Button] = [
		$GameContainer/BotoesSort/SortSuitButton,
		$GameContainer/BotoesSort/SortValueButton,
	]
	_aplicar_estilo_grupo_botoes(btns_sort, sort_normal, sort_hover, sort_pressed, Color(0.85, 0.89, 0.96))

	# 3. Botão JOGAR - destaque principal
	if is_instance_valid(_jogar_btn):
		var jogar_normal := _criar_estilo_botao(
			Color(0.85, 0.16, 0.22, 0.96),
			Color(1.0, 0.85, 0.40, 0.95),
			2, 8, 16, 8
		)
		var jogar_hover := _criar_estilo_botao(
			Color(0.98, 0.24, 0.30, 1.0),
			Color.WHITE,
			2, 8, 16, 8
		)
		var jogar_pressed := _criar_estilo_botao(
			Color(0.62, 0.10, 0.15, 1.0),
			Color(1.0, 0.85, 0.40, 0.80),
			2, 8, 16, 8
		)
		var jogar_disabled := _criar_estilo_botao(
			Color(0.25, 0.14, 0.16, 0.55),
			Color(0.45, 0.35, 0.38, 0.50),
			1, 8, 16, 8
		)
		_jogar_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_jogar_btn.add_theme_stylebox_override("normal", jogar_normal)
		_jogar_btn.add_theme_stylebox_override("hover", jogar_hover)
		_jogar_btn.add_theme_stylebox_override("pressed", jogar_pressed)
		_jogar_btn.add_theme_stylebox_override("disabled", jogar_disabled)
		_jogar_btn.add_theme_color_override("font_color", Color.WHITE)
		_jogar_btn.add_theme_color_override("font_hover_color", Color.WHITE)
		_jogar_btn.add_theme_color_override("font_disabled_color", Color(0.65, 0.60, 0.62))

	# 4. Botão DESCARTAR - ação secundária / neutra
	if is_instance_valid(_descartar_btn):
		var desc_normal := _criar_estilo_botao(
			Color(0.16, 0.18, 0.24, 0.90),
			Color(0.50, 0.55, 0.65, 0.70),
			2, 8, 14, 7
		)
		var desc_hover := _criar_estilo_botao(
			Color(0.24, 0.27, 0.35, 0.98),
			Color(0.80, 0.85, 0.95, 0.95),
			2, 8, 14, 7
		)
		var desc_pressed := _criar_estilo_botao(
			Color(0.11, 0.13, 0.18, 1.0),
			Color(0.50, 0.55, 0.65, 0.85),
			2, 8, 14, 7
		)
		var desc_disabled := _criar_estilo_botao(
			Color(0.12, 0.13, 0.16, 0.50),
			Color(0.30, 0.32, 0.38, 0.45),
			1, 8, 14, 7
		)
		_descartar_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_descartar_btn.add_theme_stylebox_override("normal", desc_normal)
		_descartar_btn.add_theme_stylebox_override("hover", desc_hover)
		_descartar_btn.add_theme_stylebox_override("pressed", desc_pressed)
		_descartar_btn.add_theme_stylebox_override("disabled", desc_disabled)
		_descartar_btn.add_theme_color_override("font_color", Color(0.90, 0.92, 0.96))
		_descartar_btn.add_theme_color_override("font_hover_color", Color.WHITE)
		_descartar_btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.58, 0.64))

	_atualizar_destaque_estrutura()

func _atualizar_destaque_estrutura() -> void:
	var btn_lista: Button = $BarraLateral/BotoesEstruturas/btnLista
	var btn_hash: Button = $BarraLateral/BotoesEstruturas/btnHash

	var inativo := _criar_estilo_botao(
		Color(0.12, 0.16, 0.24, 0.90),
		Color(0.45, 0.62, 0.85, 0.70),
		2, 6, 12, 6
	)
	var ativo := _criar_estilo_botao(
		Color(0.18, 0.45, 0.78, 0.98),
		Color(0.45, 0.92, 1.0, 1.0),
		2, 6, 12, 6
	)

	if is_instance_valid(btn_lista):
		btn_lista.add_theme_stylebox_override("normal", ativo if _estrutura_atual == &"lista" else inativo)
	if is_instance_valid(btn_hash):
		btn_hash.add_theme_stylebox_override("normal", ativo if _estrutura_atual == &"hash" else inativo)
