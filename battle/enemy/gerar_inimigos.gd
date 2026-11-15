@tool
extends EditorScript

const PASTA_COMPORTAMENTOS := "res://battle/enemy/comportamentos/"
const PASTA_DADOS := "res://battle/enemy/dados/"
const SPRITE_TOPERA := "res://assets/sprites/enemy/topera.png"
const SPRITE_TEMP := "res://assets/sprites/enemy/red.png" # ajuste para o nome exato do seu arquivo

const COMPORTAMENTOS := [
	{"id": "escudo", "classe": "CompEscudo", "corpo": """
func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	if inimigo.turno_atual % 2 == 0:
		inimigo.definir_intencao("Escudo (+10)")
	else:
		inimigo.definir_intencao("Atacar (%d)" % inimigo.ataque)

func ao_agir(inimigo: Control, _jogador: Control, ctx: Dictionary) -> bool:
	var usou_escudo: bool = (inimigo.turno_atual % 2 == 0)
	inimigo.turno_atual += 1
	atualizar_intencao(inimigo, ctx)
	if usou_escudo:
		inimigo.armadura += 10
		inimigo._atualizar_barra()
		return false
	return true
"""},
	{"id": "regen", "classe": "CompRegen", "corpo": """
func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	inimigo.definir_intencao("Atacar (%d) + Regen" % inimigo.ataque)

func ao_fim_jogada_jogador(inimigo: Control, _ctx: Dictionary) -> void:
	if inimigo.status.queima_turnos <= 0:
		inimigo.curar(5)
"""},
	{"id": "pesado", "classe": "CompPesado", "corpo": """
func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	if inimigo.turno_atual % 2 == 0:
		inimigo.definir_intencao("Carregando...")
	else:
		inimigo.definir_intencao("Golpe Pesado (%d)" % int(inimigo.ataque * 2.5))

func ao_agir(inimigo: Control, jogador: Control, ctx: Dictionary) -> bool:
	var carregando: bool = (inimigo.turno_atual % 2 == 0)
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
"""},
]

const INIMIGOS := [
	{"id": "topera", "nome": "Toupeira", "vida": 25, "ataque": 2, "sala": NoMapa.Tipo.FACIL, "sprite": SPRITE_TOPERA, "comp": ""},
	{"id": "inimigo_escudo", "nome": "Inimigo Defensivo", "vida": 40, "ataque": 4, "sala": NoMapa.Tipo.FACIL, "sprite": SPRITE_TEMP, "comp": "escudo"},
	{"id": "inimigo_regen", "nome": "Inimigo Regenerador", "vida": 65, "ataque": 5, "sala": NoMapa.Tipo.MEDIO, "sprite": SPRITE_TEMP, "comp": "regen"},
	{"id": "inimigo_pesado", "nome": "Inimigo Pesado", "vida": 110, "ataque": 6, "sala": NoMapa.Tipo.DIFICIL, "sprite": SPRITE_TEMP, "comp": "pesado"},
]

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(PASTA_COMPORTAMENTOS)
	DirAccess.make_dir_recursive_absolute(PASTA_DADOS)

	for c in COMPORTAMENTOS:
		var caminho: String = PASTA_COMPORTAMENTOS + "comp_" + c.id + ".gd"
		var f := FileAccess.open(caminho, FileAccess.WRITE)
		f.store_string("class_name %s\nextends EnemyComportamento\n%s" % [c.classe, c.corpo])
		f.close()

	EditorInterface.get_resource_filesystem().scan()

	for d in INIMIGOS:
		var e := EnemyData.new()
		e.id = StringName(d.id)
		e.nome = d.nome
		e.vida_max = d.vida
		e.ataque = d.ataque
		e.tipo_sala = d.sala
		if ResourceLoader.exists(d.sprite):
			e.arte = load(d.sprite)
		if d.comp != "":
			var script_comp = load(PASTA_COMPORTAMENTOS + "comp_" + d.comp + ".gd")
			if script_comp and script_comp.can_instantiate():
				e.comportamento = script_comp.new()
		else:
			e.comportamento = EnemyComportamento.new()
		ResourceSaver.save(e, PASTA_DADOS + d.id + ".tres")

	EditorInterface.get_resource_filesystem().scan()
	print("Inimigos gerados com sucesso!")
