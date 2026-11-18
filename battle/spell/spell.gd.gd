class_name Spell
extends Resource

var cartas_validas: Array[CardData] = []
var poder_base: int = 0

var fogo: int
var gelo: int
var vento: int
var raio: int

var quantidade_acertos := 0
var multiplicador := 0.0
var dano_por_acerto := 0

var MULTIPLICADOR_BASE := 1.0
var MOD_QUEIMADURA := 3
var MOD_ARMADURA := 3
var NUM_ACERTOS_BASE := 1
var MOD_VENTO := 0.10
var MOD_RAIO := 0.25

var quantidade_queimadura := 0
var quantidade_armadura := 0

var elemento_dominante: CardData.Naipe = -1
var naipe: StringName

func update(battle: Battle, cartas: Array[CardData], poder: int) -> void:
	cartas_validas = cartas.duplicate()
	
	if (cartas_validas.is_empty()):
		reset()
		return
	
	poder_base = poder
	
	var contagem := {
		CardData.Naipe.FOGO: 0,
		CardData.Naipe.GELO: 0,
		CardData.Naipe.VENTO: 0,
		CardData.Naipe.RAIO: 0,
	}
	for carta in cartas_validas:
		contagem[carta.naipe] += 1

	fogo = contagem[CardData.Naipe.FOGO]
	gelo = contagem[CardData.Naipe.GELO]
	vento = contagem[CardData.Naipe.VENTO]
	raio = contagem[CardData.Naipe.RAIO]

	var maior_contagem := -1
	for elemento in contagem:
		if contagem[elemento] > maior_contagem:
			maior_contagem = contagem[elemento]
			elemento_dominante = elemento
	
	naipe = battle._naipe_puro(cartas_validas)

	quantidade_acertos = vento + NUM_ACERTOS_BASE
	multiplicador = MULTIPLICADOR_BASE + (MOD_VENTO * vento) + (MOD_RAIO * raio)
	dano_por_acerto = int(round((poder * multiplicador) / quantidade_acertos))
	
	quantidade_armadura = gelo * MOD_ARMADURA
	quantidade_queimadura = fogo * MOD_QUEIMADURA
	
func reset() -> void:
	fogo = 0
	gelo = 0
	vento = 0
	raio = 0

	poder_base = 0

	quantidade_acertos = 0
	multiplicador = 0
	dano_por_acerto = 0

	quantidade_queimadura = 0
	quantidade_armadura = 0

	elemento_dominante = -1
	naipe = &""
	
func getPreview() -> Dictionary:
	return {
		"elemento": elemento_dominante,
		"poder": poder_base,
		"multiplicador": multiplicador,
		"acertos": quantidade_acertos,
		"dano": dano_por_acerto,
		"armadura": quantidade_armadura,
		"queimadura": quantidade_queimadura,
		
		"fogo": fogo,
		"gelo": gelo,
		"vento": vento,
		"raio": raio
	}

func recalcular_dano(poder: int) -> void:
	dano_por_acerto = int(round(
		(poder * multiplicador) / quantidade_acertos
	))

func cast(battle: Battle, ctx: Dictionary) -> void:
	for indice in range(quantidade_acertos):
		var zona: EnemySlot = await battle.obter_alvo()
		if zona == null:
			break
		var alvo := zona.obter_inimigo()
		if alvo == null:
			continue

		ctx["inimigo"] = alvo
		var antes := alvo._vida
		battle.aplicar_dano(alvo, elemento_dominante, dano_por_acerto, ctx)

		if fogo > 0:
			battle.aplicar_queimadura(alvo, 3 * fogo)
		if gelo > 0:
			battle.aplicar_armadura(battle._jogador, 3 * gelo)

		Run.dbg("%s levou %d (vida %d -> %d) | queimadura +%d | armadura +%d" % [
			alvo.name, dano_por_acerto, antes, alvo._vida, 3 * fogo, 3 * gelo
		])

		if naipe != &"":
			Run.mao_pura(naipe, ctx)
		if is_instance_valid(alvo) and alvo._vida > 0 \
				and Run.inimigo_executado(alvo._vida, alvo._vida_max, ctx):
			battle.aplicar_dano(alvo, CardData.Naipe.FOGO, alvo._vida)
