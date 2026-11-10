@tool
extends EditorScript

# Rodar: abrir este arquivo no editor de script e File > Run (Ctrl+Shift+X)

const PASTA_EFEITOS := "res://jokers/efeitos/"
const PASTA_DADOS := "res://jokers/dados/"
const SOBRESCREVER := false   # true = reescreve os .gd de efeito que já existem

const EFEITOS := [
	{"id": "overclock_nucleo", "classe": "EfeitoOverclockNucleo", "corpo": """
func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	if naipe != &"fogo":
		return
	var inimigo = ctx.get("inimigo")
	if inimigo == null:
		return
	inimigo.receber_dano(ctx.get("dano_bruto", 10.0))   # burst
	inimigo.queimar(5.0, 3)                              # dano por turno, turnos
"""},
	{"id": "zero_absoluto", "classe": "EfeitoZeroAbsoluto", "corpo": """
func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	if naipe != &"gelo":
		return
	var inimigo = ctx.get("inimigo")
	if inimigo:
		inimigo.congelar(1)
"""},
	{"id": "sobrecarga_tensao", "classe": "EfeitoSobrecargaTensao", "corpo": """
func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	if naipe != &"raio":
		return
	var inimigo = ctx.get("inimigo")
	if inimigo:
		inimigo.atrasar_ataque(1)
"""},
	{"id": "ciclone", "classe": "EfeitoCiclone", "corpo": """
func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	if naipe != &"vento":
		return
	var inimigo = ctx.get("inimigo")
	if inimigo:
		inimigo.enfraquecer_proximo_ataque(0.5)
"""},
	{"id": "colisao_enderecamento", "classe": "EfeitoColisaoEnderecamento", "corpo": """
# ctx["valores"]: Array[int] com os valores das cartas jogadas
func modificar_dano_bruto(dano: float, ctx: Dictionary) -> float:
	if ctx.get("estrutura") != &"hash":
		return dano
	var valores: Array = ctx.get("valores", [])
	var colisoes := 0
	for i in valores.size():
		for k in range(i + 1, valores.size()):
			if absi(valores[i] - valores[k]) <= 1:   # repetida ou vizinha
				colisoes += 1
	return dano * pow(1.3, colisoes)
"""},
	{"id": "ponteiro_salto_critico", "classe": "EfeitoPonteiroSaltoCritico", "corpo": """
# ctx["valores"]: Array[int] com os valores das cartas jogadas
func modificar_dano_bruto(dano: float, ctx: Dictionary) -> float:
	if ctx.get("estrutura") != &"lista":
		return dano
	var v: Array = ctx.get("valores", []).duplicate()
	if v.size() < 3:
		return dano
	v.sort()
	var lacunas := []
	for i in range(1, v.size()):
		lacunas.append(v[i] - v[i - 1])
	var contagem := {}
	for l in lacunas:
		contagem[l] = contagem.get(l, 0) + 1
	var iguais: int = contagem.values().max()   # quantas lacunas repetem a mesma distância
	var mult := 1.0 + 0.25 * (iguais - 1)
	if iguais == lacunas.size():
		mult *= 1.5                              # simetria perfeita
	return dano * mult
"""},
	{"id": "algoritmo_otimizado", "classe": "EfeitoAlgoritmoOtimizado", "corpo": """
func bonus_moedas_fim_fase(ctx: Dictionary) -> int:
	var maos: int = ctx.get("maos_jogadas", 99)
	return maxi(0, 6 - maos) * 3
"""},
	{"id": "open_source", "classe": "EfeitoOpenSource", "corpo": """
func preco_loja(preco: int) -> int:
	return int(preco * 0.75)

func rerolls_gratis() -> int:
	return 1
"""},
	{"id": "garbage_collector", "classe": "EfeitoGarbageCollector", "corpo": """
func ao_descartar(cartas: Array, ctx: Dictionary) -> void:
	var inimigo = ctx.get("inimigo")
	if inimigo:
		inimigo.receber_dano(cartas.size() * 2.0)
"""},
	{"id": "memory_leak", "classe": "EfeitoMemoryLeak", "corpo": """
var acumulado := 0.0

func ao_iniciar_fase(ctx: Dictionary) -> void:
	acumulado = 0.0

func ao_jogar_mao(ctx: Dictionary) -> void:
	acumulado += ctx.get("mao_restante", []).size() * 0.1

func modificar_dano_bruto(dano: float, ctx: Dictionary) -> float:
	return dano * (1.0 + acumulado)
"""},
	{"id": "deadlock", "classe": "EfeitoDeadlock", "corpo": """
var usado := false
var turnos_pela_metade := 0

func ao_iniciar_fase(ctx: Dictionary) -> void:
	usado = false
	turnos_pela_metade = 0

# false = cancela o ataque do deus
func ao_ataque_inimigo(ctx: Dictionary) -> bool:
	if usado:
		return true
	usado = true
	turnos_pela_metade = 2
	ctx["turnos_seguidos"] = 2   # a batalha precisa dar 2 turnos seguidos ao jogador
	return false

func ao_jogar_mao(ctx: Dictionary) -> void:
	if turnos_pela_metade > 0:
		ctx["multiplicador_dano"] = ctx.get("multiplicador_dano", 1.0) * 0.5
		turnos_pela_metade -= 1
"""},
	{"id": "bsod", "classe": "EfeitoBsod", "corpo": """
# true = executa o deus
func ao_vida_inimigo(vida_atual: float, vida_max: float, ctx: Dictionary) -> bool:
	var limite := 0.03 if ctx.get("eh_chefe", false) else 0.10
	return vida_atual / vida_max < limite
"""},
]

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(PASTA_EFEITOS)

	# 1) escreve os scripts de efeito
	for e in EFEITOS:
		var caminho: String = PASTA_EFEITOS + "efeito_" + e.id + ".gd"
		if FileAccess.file_exists(caminho) and not SOBRESCREVER:
			print("Pulado (já existe): ", caminho)
			continue
		var f := FileAccess.open(caminho, FileAccess.WRITE)
		if f == null:
			push_error("Não consegui escrever " + caminho)
			continue
		f.store_string("class_name %s\nextends JokerEfeito\n%s" % [e.classe, e.corpo])
		f.close()
		print("Escrito: ", caminho)

	EditorInterface.get_resource_filesystem().scan()

	# 2) liga cada efeito ao .tres do Joker (a arte já colocada é preservada)
	for e in EFEITOS:
		var tres: String = PASTA_DADOS + e.id + ".tres"
		var gd: String = PASTA_EFEITOS + "efeito_" + e.id + ".gd"
		if not ResourceLoader.exists(tres):
			push_warning("Sem .tres para " + e.id + " (rode o gerar_jokers antes)")
			continue
		var s = load(gd)
		if not (s is GDScript and s.can_instantiate()):
			push_warning("Efeito com erro, não ligado: " + gd)
			continue
		var j = load(tres)
		j.efeito = s.new()
		ResourceSaver.save(j, tres)
		print("Ligado: ", e.id)
