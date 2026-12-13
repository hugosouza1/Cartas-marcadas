@tool
extends EditorScript


const SPRITE_TOPERA := "res://assets/sprites/enemy/topera.png"
const SPRITE_TEMP := "res://assets/sprites/enemy/red.png"
const SPRITES_PATH := "res://assets/sprites/enemy/"

const PASTA_DADOS := "res://battle/enemy/dados/"
const PASTA_COMPORTAMENTOS := "res://battle/enemy/comportamentos/"

const COMPORTAMENTOS := [
	{
		"id": "escudo",
		"classe": "CompEscudo",
		"corpo": """
func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	if inimigo.turno_atual % 2 == 0:
		inimigo.definir_intencao("Escudo (+10)")
	else:
		inimigo.definir_intencao("Atacar (%d)" % inimigo.ataque)

func ao_agir(inimigo: Control, _jogador: Control, ctx: Dictionary) -> bool:
	var usou_escudo: bool = inimigo.turno_atual % 2 == 0
	inimigo.turno_atual += 1
	atualizar_intencao(inimigo, ctx)

	if usou_escudo:
		inimigo.armadura += 10
		inimigo._atualizar_barra()
		return false

	return true
"""
	},
	{
		"id": "regen",
		"classe": "CompRegen",
		"corpo": """
func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	inimigo.definir_intencao("Atacar (%d) + Regen" % inimigo.ataque)

func ao_fim_jogada_jogador(inimigo: Control, _ctx: Dictionary) -> void:
	if inimigo.status.queima_turnos <= 0:
		inimigo.curar(5)
"""
	},
	{
		"id": "pesado",
		"classe": "CompPesado",
		"corpo": """
func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	if inimigo.turno_atual % 2 == 0:
		inimigo.definir_intencao("Carregando...")
	else:
		inimigo.definir_intencao("Golpe Pesado (%d)" % int(inimigo.ataque * 2.5))

func ao_agir(inimigo: Control, jogador: Control, ctx: Dictionary) -> bool:
	var carregando: bool = inimigo.turno_atual % 2 == 0
	inimigo.turno_atual += 1
	atualizar_intencao(inimigo, ctx)

	if carregando:
		return false

	var dano := int(inimigo.ataque * 2.5)

	if inimigo.status.fraco:
		dano = int(dano * inimigo.status.fator_fraco)
		inimigo.status.fraco = false

	jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.FISICO, dano))
	return false
"""
	},
	{
		"id": "curandeiro",
		"classe": "CompCurandeiro",
		"corpo": """
func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	if inimigo.turno_atual % 3 == 2:
		inimigo.definir_intencao("Curar (+8)")
	else:
		inimigo.definir_intencao("Atacar (%d)" % inimigo.ataque)

func ao_agir(inimigo: Control, _jogador: Control, ctx: Dictionary) -> bool:
	var vai_curar: bool = inimigo.turno_atual % 3 == 2
	inimigo.turno_atual += 1
	atualizar_intencao(inimigo, ctx)

	if vai_curar:
		inimigo.curar(8)
		return false

	return true
"""
	},
	{
		"id": "rapido",
		"classe": "CompRapido",
		"corpo": """
func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	inimigo.definir_intencao("Ataque Duplo (%d + %d)" % [inimigo.ataque, inimigo.ataque])

func ao_agir(inimigo: Control, jogador: Control, ctx: Dictionary) -> bool:
	inimigo.turno_atual += 1

	var dano: int = inimigo.ataque

	if inimigo.status.fraco:
		dano = int(dano * inimigo.status.fator_fraco)
		inimigo.status.fraco = false

	jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.FISICO, dano))
	jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.FISICO, dano))

	atualizar_intencao(inimigo, ctx)
	return false
"""
	},
	{
		"id": "berserker",
		"ato": 2,
		"pontos": 5,
		"ato": 2,
		"classe": "CompBerserker",
		"corpo": """
func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	if inimigo.turno_atual % 3 == 2:
		inimigo.definir_intencao("Fúria (%d)" % int(inimigo.ataque * 3))
	else:
		inimigo.definir_intencao("Atacar (%d)" % inimigo.ataque)

func ao_agir(inimigo: Control, jogador: Control, ctx: Dictionary) -> bool:
	var furia: bool = inimigo.turno_atual % 3 == 2
	inimigo.turno_atual += 1
	atualizar_intencao(inimigo, ctx)

	if not furia:
		return true

	var dano := int(inimigo.ataque * 3)

	if inimigo.status.fraco:
		dano = int(dano * inimigo.status.fator_fraco)
		inimigo.status.fraco = false

	jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.FISICO, dano))
	return false
"""
	},
	{
		"id": "hidra",
		"ato": 0,
		"pontos": 0,
		"ato": 0,
		"classe": "CompHidra",
		"corpo": """
const CABECAS_INICIAIS := 3
const CABECAS_MAX := 5
const CURA_POR_CABECA := 8

var cabecas := CABECAS_INICIAIS
var _vida_ultimo_turno := -1

func ao_iniciar_batalha(inimigo: Control, ctx: Dictionary) -> void:
	cabecas = CABECAS_INICIAIS
	_vida_ultimo_turno = inimigo._vida
	atualizar_intencao(inimigo, ctx)

func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	var queimando: bool = inimigo.status.queima_turnos > 0
	var ferida: bool = _vida_ultimo_turno > 0 and inimigo._vida < _vida_ultimo_turno

	if ferida and not queimando:
		var novas := mini(cabecas + 1, CABECAS_MAX)
		inimigo.definir_intencao("Regenerar + Cabeça (%d×%d)" % [novas, inimigo.ataque])
	elif queimando:
		inimigo.definir_intencao("Cauterizada! Atacar (%d×%d)" % [cabecas, inimigo.ataque])
	else:
		inimigo.definir_intencao("Mordida Múltipla (%d×%d)" % [cabecas, inimigo.ataque])

func ao_fim_jogada_jogador(inimigo: Control, ctx: Dictionary) -> void:
	atualizar_intencao(inimigo, ctx)

func ao_agir(inimigo: Control, jogador: Control, ctx: Dictionary) -> bool:
	var queimando: bool = inimigo.status.queima_turnos > 0
	var ferida: bool = _vida_ultimo_turno > 0 and inimigo._vida < _vida_ultimo_turno

	if ferida and not queimando:
		if cabecas < CABECAS_MAX:
			cabecas += 1
			inimigo._mostrar_texto_flutuante("+1 Cabeça! (%d)" % cabecas, Color(1.0, 0.78, 0.2))
		inimigo.curar(CURA_POR_CABECA * cabecas)

	var dano_por_cabeca: int = inimigo.ataque
	if inimigo.status.fraco:
		dano_por_cabeca = int(dano_por_cabeca * inimigo.status.fator_fraco)
		inimigo.status.fraco = false

	for i in range(cabecas):
		if not is_instance_valid(jogador) or jogador._vida <= 0:
			break
		inimigo.animar_ataque(18.0)
		await inimigo.get_tree().create_timer(0.12).timeout
		jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.FISICO, dano_por_cabeca))
		await inimigo.get_tree().create_timer(0.12).timeout

	_vida_ultimo_turno = inimigo._vida
	atualizar_intencao(inimigo, ctx)
	return false
"""
	},
	{
		"id": "demeter",
		"ato": 1,
		"pontos": 0,
		"ato": 1,
		"classe": "CompDemeter",
		"corpo": """
enum Estacao {
	INVERNO,
	PRIMAVERA,
	VERAO,
	OUTONO,
}

var estacao_atual: Estacao = Estacao.INVERNO

func ao_iniciar_batalha(inimigo: Control, ctx: Dictionary) -> void:
	estacao_atual = Estacao.INVERNO
	_aplicar_afinidade_estacao(inimigo)
	atualizar_intencao(inimigo, ctx)

func _aplicar_afinidade_estacao(inimigo: Control) -> void:
	inimigo.resistencia_fogo = 1.0
	inimigo.resistencia_gelo = 1.0
	inimigo.resistencia_vento = 1.0
	inimigo.resistencia_raio = 1.0

	match estacao_atual:
		Estacao.INVERNO:
			inimigo.resistencia_gelo = 0.5
			inimigo.resistencia_fogo = 1.5
		Estacao.PRIMAVERA:
			inimigo.resistencia_vento = 0.5
			inimigo.resistencia_raio = 1.5
		Estacao.VERAO:
			inimigo.resistencia_fogo = 0.5
			inimigo.resistencia_gelo = 1.5
		Estacao.OUTONO:
			inimigo.resistencia_raio = 0.5
			inimigo.resistencia_vento = 1.5

func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	match estacao_atual:
		Estacao.INVERNO:
			inimigo.definir_intencao("[Inverno] Geada + Escudo (%d)" % inimigo.ataque)
		Estacao.PRIMAVERA:
			inimigo.definir_intencao("[Primavera] Florescer + Cura (%d)" % inimigo.ataque)
		Estacao.VERAO:
			inimigo.definir_intencao("[Verão] Calor Escaldante (%d)" % int(inimigo.ataque * 1.4))
		Estacao.OUTONO:
			inimigo.definir_intencao("[Outono] Vento Murchante (%d)" % inimigo.ataque)

func ao_agir(inimigo: Control, jogador: Control, ctx: Dictionary) -> bool:
	var dano_base: int = inimigo.ataque
	if inimigo.status.fraco:
		dano_base = int(dano_base * inimigo.status.fator_fraco)
		inimigo.status.fraco = false

	inimigo.animar_ataque(20.0)

	match estacao_atual:
		Estacao.INVERNO:
			inimigo.adicionar_armadura(12)
			jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.GELO, dano_base))
			if jogador.has_method("congelar"):
				jogador.congelar(1)
		Estacao.PRIMAVERA:
			inimigo.curar(15)
			jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.VENTO, dano_base))
		Estacao.VERAO:
			var dano_verao := int(dano_base * 1.4)
			jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.FOGO, dano_verao))
			if jogador.has_method("adicionar_queimadura"):
				jogador.adicionar_queimadura(4, 2)
		Estacao.OUTONO:
			jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.RAIO, dano_base))
			if jogador.has_method("enfraquecer_proximo_ataque"):
				jogador.enfraquecer_proximo_ataque(0.6)

	estacao_atual = ((estacao_atual + 1) % 4) as Estacao
	_aplicar_afinidade_estacao(inimigo)
	atualizar_intencao(inimigo, ctx)
	return false
"""
	}
]

const INIMIGOS := [
	# MAPA 1 - INIMIGOS FÁCEIS

	#{
		#"id": "topera",
		#"nome": "Toupeira Mecânica",
		#"vida": 25,
		#"ataque": 2,
		#"sala": NoMapa.Tipo.FACIL,
		#"sprite": "topera.png",
		#"comp": ""
	#},
	{
		"id": "hoplita",
		"pontos": 2,
		"ato": 0,
		"nome": "Hoplita",
		"vida": 40,
		"ataque": 4,
		"sprite": "hoplita.png",
		"comp": "escudo"
	},
	{
		"id": "arqueira",
		"pontos": 2,
		"ato": 0,
		"nome": "Arqueira Grega",
		"vida": 30,
		"ataque": 6,
		"sprite": "arqueira.png",
		"comp": ""
	},

	# MAPA 2 - INIMIGOS MÉDIOS

	{
		"id": "sacerdote",
		"pontos": 3,
		"ato": 1,
		"nome": "Sacerdote de Apolo",
		"vida": 65,
		"ataque": 5,
		"sprite": "sacerdote.png",
		"comp": "curandeiro"
	},
	{
		"id": "minotauro",
		"pontos": 4,
		"ato": 1,
		"nome": "Minotauro",
		"vida": 100,
		"ataque": 8,
		"sprite": "minotauro.png",
		"comp": "pesado"
	},
	{
		"id": "medusa",
		"pontos": 3,
		"ato": 1,
		"nome": "Medusa",
		"vida": 75,
		"ataque": 7,
		"sprite": "medusa.png",
		"comp": "regen"
	},

	# MAPA 3 - INIMIGOS DIFÍCEIS

	{
		"id": "ciclope",
		"pontos": 6,
		"ato": 2,
		"nome": "Ciclope",
		"vida": 150,
		"ataque": 12,
		"sprite": "ciclope.png",
		"comp": "pesado"
	},
	{
		"id": "berserker",
		"nome": "Guerreiro Berserker",
		"vida": 120,
		"ataque": 7,
		"sprite": "berserker.png",
		"comp": "berserker"
	},

	# CHEFES DE ATO

	{
		"id": "hidra",
		"nome": "Hidra de Lerna",
		"vida": 260,
		"ataque": 6,
		"sprite": "hidra.png",
		"comp": "hidra"
	},
	{
		"id": "demeter",
		"nome": "Deméter",
		"vida": 340,
		"ataque": 10,
		"sprite": "demeter.png",
		"comp": "demeter"
	},
	{
		"id": "guardiao_olimpo",
		"ato": 2,
		"pontos": 8,
		"ato": 2,
		"nome": "Guardião do Olimpo",
		"vida": 300,
		"ataque": 15,
		"sprite": "guardiao_olimpo.png",
		"comp": "rapido"
	}
]


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(PASTA_COMPORTAMENTOS)
	DirAccess.make_dir_recursive_absolute(PASTA_DADOS)

	# ETAPA 1: Gerar os scripts de comportamento.
	for c in COMPORTAMENTOS:
		var caminho: String = PASTA_COMPORTAMENTOS + "comp_" + String(c.id) + ".gd"
		var f := FileAccess.open(caminho, FileAccess.WRITE)

		if f == null:
			push_error("Não foi possível criar: " + caminho)
			return

		f.store_string(
			"class_name %s\nextends EnemyComportamento\n%s"
			% [c.classe, c.corpo]
		)
		f.close()

	print("Scripts de comportamento gerados.")

	# ETAPA 2: Atualizar o sistema de arquivos.
	EditorInterface.get_resource_filesystem().scan()

	# ETAPA 3: Criar os recursos dos inimigos.
	for d in INIMIGOS:
		var e := EnemyData.new()

		e.id = StringName(d.id)
		e.nome = d.nome
		e.vida_max = d.vida
		e.ataque = d.ataque
		e.pontos = d.get("pontos", 1)
		e.ato = d.get("ato", Run.Ato.ATO_1)
		
		var sprite_name := String(d.get("sprite", "")).strip_edges()
		var path := sprite_name if sprite_name.begins_with("res://") else SPRITES_PATH.path_join(sprite_name)

		if not sprite_name.is_empty() and ResourceLoader.exists(path):
			e.arte = load(path)
		else:
			push_warning("Sprite não encontrado: " + path)

		if d.comp != "":
			var caminho_comp: String = PASTA_COMPORTAMENTOS + "comp_" + String(d.comp) + ".gd"
			var script_comp = load(caminho_comp)

			if script_comp == null:
				push_error("Não foi possível carregar: " + caminho_comp)
				continue

			if not script_comp is GDScript:
				push_error("Arquivo não é um GDScript válido: " + caminho_comp)
				continue

			var erro_reload: Error = script_comp.reload()

			if erro_reload != OK:
				push_error("Erro ao compilar comportamento: " + caminho_comp)
				continue

			e.comportamento = script_comp.new()
		else:
			e.comportamento = EnemyComportamento.new()

		var caminho_dados: String = PASTA_DADOS + String(d.id) + ".tres"
		var erro := ResourceSaver.save(e, caminho_dados)

		if erro != OK:
			push_error("Erro ao salvar inimigo: " + caminho_dados)
		else:
			print("Inimigo criado: ", d.nome)

	# ETAPA 4: Atualizar novamente o sistema de arquivos.
	EditorInterface.get_resource_filesystem().scan()

	print("Geração dos inimigos finalizada.")
