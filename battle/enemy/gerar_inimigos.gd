
@tool
extends EditorScript


const SPRITE_TOPERA := "res://assets/sprites/enemy/topera.png"
const SPRITE_TEMP := "res://assets/sprites/enemy/red.png"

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

	jogador.receber_dano(dano)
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

	var dano := inimigo.ataque

	if inimigo.status.fraco:
		dano = int(dano * inimigo.status.fator_fraco)
		inimigo.status.fraco = false

	jogador.receber_dano(dano)
	jogador.receber_dano(dano)

	atualizar_intencao(inimigo, ctx)
	return false
"""
	},
	{
		"id": "berserker",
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

	jogador.receber_dano(dano)
	return false
"""
	}
]

const INIMIGOS := [
	# MAPA 1 - INIMIGOS FÁCEIS

	{
		"id": "topera",
		"nome": "Toupeira Mecânica",
		"vida": 25,
		"ataque": 2,
		"sala": NoMapa.Tipo.FACIL,
		"sprite": SPRITE_TOPERA,
		"comp": ""
	},
	{
		"id": "hoplita",
		"nome": "Hoplita",
		"vida": 40,
		"ataque": 4,
		"sala": NoMapa.Tipo.FACIL,
		"sprite": SPRITE_TEMP,
		"comp": "escudo"
	},
	{
		"id": "arqueiro",
		"nome": "Arqueiro Grego",
		"vida": 30,
		"ataque": 6,
		"sala": NoMapa.Tipo.FACIL,
		"sprite": SPRITE_TEMP,
		"comp": ""
	},

	# MAPA 2 - INIMIGOS MÉDIOS

	{
		"id": "sacerdote",
		"nome": "Sacerdote de Apolo",
		"vida": 65,
		"ataque": 5,
		"sala": NoMapa.Tipo.MEDIO,
		"sprite": SPRITE_TEMP,
		"comp": "curandeiro"
	},
	{
		"id": "minotauro",
		"nome": "Minotauro",
		"vida": 100,
		"ataque": 8,
		"sala": NoMapa.Tipo.MEDIO,
		"sprite": SPRITE_TEMP,
		"comp": "pesado"
	},
	{
		"id": "medusa",
		"nome": "Medusa",
		"vida": 75,
		"ataque": 7,
		"sala": NoMapa.Tipo.MEDIO,
		"sprite": SPRITE_TEMP,
		"comp": "regen"
	},

	# MAPA 3 - INIMIGOS DIFÍCEIS

	{
		"id": "ciclope",
		"nome": "Ciclope",
		"vida": 150,
		"ataque": 12,
		"sala": NoMapa.Tipo.DIFICIL,
		"sprite": SPRITE_TEMP,
		"comp": "pesado"
	},
	{
		"id": "berserker",
		"nome": "Guerreiro Berserker",
		"vida": 120,
		"ataque": 10,
		"sala": NoMapa.Tipo.DIFICIL,
		"sprite": SPRITE_TEMP,
		"comp": "berserker"
	},

	# CHEFE FINAL

	{
		"id": "guardiao_olimpo",
		"nome": "Guardião do Olimpo",
		"vida": 300,
		"ataque": 15,
		"sala": NoMapa.Tipo.BOSS,
		"sprite": SPRITE_TEMP,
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
		e.tipo_sala = d.sala

		if ResourceLoader.exists(d.sprite):
			e.arte = load(d.sprite)
		else:
			push_warning("Sprite não encontrado: " + d.sprite)

		if d.comp != "":
			var caminho_comp: String = PASTA_COMPORTAMENTOS + "comp_" + String(d.comp) + ".gd"
			var script_comp = load(caminho_comp)

			if script_comp == null:
				push_error("Não foi possível carregar: " + caminho_comp)
				continue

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
