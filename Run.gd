extends Node

enum Ato {
	ATO_1,
	ATO_2,
	ATO_3
}

enum OrigemMapa {
	NOVO_ATO,
	RETORNO_EVENTO,
	VITORIA_BOSS
}

var origem_mapa: OrigemMapa = OrigemMapa.NOVO_ATO

var ato_atual: Ato = Ato.ATO_1

const CENA_INICIO := "res://inicio/inicio.tscn"
const CENA_MAPA   := "res://mapa/mapa.tscn"
const CENA_BATALHA := "res://battle/battle.tscn"
const CENA_LOJA   := "res://loja/loja.tscn"

# parâmetros por tipo de fase (ajuste depois)
const PARAMS := {
	NoMapa.Tipo.INICIO:  {"vida_inimigo": 20, "inimigos": 1, "recompensa": 10},
	NoMapa.Tipo.FACIL:   {"vida_inimigo": 30, "inimigos": 1, "recompensa": 20},
	NoMapa.Tipo.MEDIO:   {"vida_inimigo": 60, "inimigos": 1, "recompensa": 50},
	NoMapa.Tipo.DIFICIL: {"vida_inimigo": 100, "inimigos": 1, "recompensa": 75},
	NoMapa.Tipo.BOSS:    {"vida_inimigo": 300, "inimigos": 1, "recompensa": 120},
}

var loop := 0          # quantos bosses já foram mortos nesta sequência
var melhor_loop := 0   # recorde da sessão

const ESCALA_POR_LOOP := 1.15

const VIDA_BASE := 50

var multiplicador_dano: float = 1.0
var multiplicador_vida: float = 1.0
var vida_atual: int = -1

const DEBUG := true
var cartas_extras: Array[CardData] = []

var dialogo_pos_boss_pendente := false

func dbg(msg: String) -> void:
	if DEBUG:
		print("[JOKER] ", msg)


# Curas da loja: percentual da VIDA MÁXIMA recuperado. Ajuste preços e valores.
const CURAS := [
	{"nome": "Cura fraca", "percentual": 0.25, "preco": 10},
	{"nome": "Cura média", "percentual": 0.50, "preco": 20},
	{"nome": "Cura forte", "percentual": 1.00, "preco": 35},
]


# vida_atual == -1 significa "ainda não registrada" = vida cheia
func vida_cheia() -> bool:
	return vida_atual < 0 or vida_atual >= vida_maxima_jogador()


func preco_cura(i: int) -> int:
	return preco_final(CURAS[i]["preco"])


func comprar_cura(i: int) -> bool:
	if vida_cheia():
		return false   # não cobra se não vai curar nada
	if not pagar(preco_cura(i)):
		return false
	curar_jogador(CURAS[i]["percentual"])
	return true


func vida_maxima_jogador() -> int:
	return int(round(VIDA_BASE * multiplicador_vida))


func registrar_vida_jogador(valor: int) -> void:
	vida_atual = clampi(valor, 0, vida_maxima_jogador())


func curar_jogador(percentual: float) -> void:
	var cura := int(round(vida_maxima_jogador() * percentual))
	var vida := vida_maxima_jogador() if vida_atual < 0 else vida_atual
	vida_atual = mini(vida + cura, vida_maxima_jogador())


func aumentar_vida_jogador() -> void:
	var vida_antiga := vida_maxima_jogador()
	multiplicador_vida *= BONUS_VIDA
	var vida_nova := vida_maxima_jogador()

	if vida_atual < 0:
		vida_atual = vida_nova
	else:
		# Aumenta a vida atual pela mesma quantidade adicionada à vida máxima.
		vida_atual = mini(vida_atual + vida_nova - vida_antiga, vida_nova)


func aumentar_forca_jogador() -> void:
	multiplicador_dano *= BONUS_FORCA

func valor_venda(j: JokerData) -> int:
	return maxi(1, int(j.preco * 0.5))   # 50% do preço base, sem desconto de loja

func vender(j: JokerData) -> void:
	if not slots.has(j):
		return
	slots.erase(j)
	dinheiro += valor_venda(j)

func adicionar_carta(naipe: int, valor: int) -> void:
	var d := CardData.new()
	d.valor = valor
	d.naipe = naipe
	cartas_extras.append(d)


var mapa: Array[NoMapa] = []
var no_atual := 0
var dinheiro := 200
var params_batalha := {}
var tipo_batalha := NoMapa.Tipo.FACIL

const MAX_SLOTS := 5
var slots: Array[JokerData] = []

func equipar(j: JokerData) -> bool:
	if slots.size() >= MAX_SLOTS:
		return false
	var copia := j.duplicate()
	if j.efeito:
		copia.efeito = j.efeito.duplicate()
	slots.append(copia)
	return true


const PASTA_INIMIGOS := "res://battle/enemy/dados/"

func obter_inimigos(tipo: NoMapa.Tipo) -> Array[EnemyData]:
	var disponiveis: Array[EnemyData] = []

	var dir := DirAccess.open(PASTA_INIMIGOS)
	if dir == null:
		push_error("Não foi possível abrir a pasta de inimigos.")
		return disponiveis

	dir.list_dir_begin()

	var arquivo := dir.get_next()

	while arquivo != "":
		if not dir.current_is_dir() and arquivo.ends_with(".tres"):
			var inimigo := load(PASTA_INIMIGOS + arquivo) as EnemyData

			if inimigo != null and inimigo.tipo_sala == tipo:
				disponiveis.append(inimigo)

		arquivo = dir.get_next()

	dir.list_dir_end()

	return disponiveis


func sortear_inimigos(tipo: NoMapa.Tipo) -> Array[EnemyData]:
	var disponiveis := obter_inimigos(tipo)
	var selecionados: Array[EnemyData] = []

	var quantidade: int = PARAMS[tipo]["inimigos"]

	if disponiveis.is_empty():
		push_error("Nenhum inimigo cadastrado para este tipo de sala.")
		return selecionados

	disponiveis.shuffle()

	for i in range(quantidade):
		selecionados.append(disponiveis[i % disponiveis.size()])

	return selecionados



# --- Ganchos dos Jokers ---

func _efeitos() -> Array:
	var lista := []
	for j in slots:
		if j.efeito:
			lista.append(j)
	return lista

# Início da fase: zera o estado temporário (Memory Leak, Deadlock).
func iniciar_fase(ctx: Dictionary = {}) -> void:
	for j in _efeitos():
		j.efeito.ao_iniciar_fase(ctx)

# Fim da fase: soma as moedas extras (Algoritmo Otimizado).
# ctx precisa de "maos_jogadas".
func bonus_moedas(ctx: Dictionary) -> int:
	var total := 0
	for j in _efeitos():
		total += j.efeito.bonus_moedas_fim_fase(ctx)
	return total

# Ao jogar uma mão, ANTES de calcular o dano (Memory Leak, Deadlock).
func jogou_mao(ctx: Dictionary) -> void:
	for j in _efeitos():
		j.efeito.ao_jogar_mao(ctx)

# Dano bruto: passa pelo efeito de cada Joker em cadeia (hash, lista, Memory Leak).
func dano_bruto(base: float, ctx: Dictionary) -> float:
	var d := base
	for j in _efeitos():
		var antes := d
		d = j.efeito.modificar_dano_bruto(d, ctx)
		if d != antes:
			dbg("%s mudou o dano: %s -> %s" % [j.id, antes, d])   # novo
	return d * ctx.get("multiplicador_dano", 1.0)
	
	
# Mão de um único naipe: &"fogo", &"gelo", &"raio" ou &"vento".
func mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	for j in _efeitos():
		dbg("mao_pura %s -> %s" % [naipe, j.id])                  # novo
		j.efeito.ao_mao_pura(naipe, ctx)

# Garbage Collector (você já tinha esse, agora com o guard).
func descartou(cartas: Array, ctx: Dictionary) -> void:
	for j in _efeitos():
		j.efeito.ao_descartar(cartas, ctx)

func inimigo_pode_atacar(ctx: Dictionary) -> bool:
	var pode := true
	for j in _efeitos():
		if not j.efeito.ao_ataque_inimigo(ctx):
			pode = false
			dbg("%s cancelou o ataque" % j.id)                     
	return pode


func inimigo_executado(vida_atual: float, vida_max: float, ctx: Dictionary) -> bool:
	for j in _efeitos():
		if j.efeito.ao_vida_inimigo(vida_atual, vida_max, ctx):
			if j.consumivel:
				slots.erase(j)
			return true
	return false

# Loja
func rerolls_gratis() -> int:
	var total := 0
	for j in _efeitos():
		total += j.efeito.rerolls_gratis()
	return total

#= ===== = = = 

func modulo(base: int) -> int:
	var m := base
	for j in _efeitos():
		m = j.efeito.modificar_modulo(m)
	return m

func preco_final(preco: int) -> int:
	var p := preco
	for j in _efeitos():
		p = j.efeito.preco_loja(p)
	return p


# --- Loja: preços e regras ---
const PRECO_CARTA := 15
const PRECO_REROLL := 5
const PRECO_VIDA_BASE := 30
const PRECO_FORCA_BASE := 40
const PASSO_PRECO_ITEM := 10          # cada compra do mesmo item encarece em +10
const BONUS_VIDA := 1.20              # +20% de vida máxima por compra
const BONUS_FORCA := 1.15             # +15% de dano por compra
const PASTA_JOKERS := "res://jokers/dados/"   # AJUSTE: pasta dos .tres de JokerData

var compras_vida := 0
var compras_forca := 0


func pagar(valor: int) -> bool:
	if dinheiro < valor:
		return false
	dinheiro -= valor
	return true


func comprar_carta(naipe: int, valor: int) -> bool:
	if not pagar(preco_final(PRECO_CARTA)):
		return false
	adicionar_carta(naipe, valor)
	return true


func comprar_joker(j: JokerData) -> bool:
	var preco := preco_final(j.preco)
	if dinheiro < preco:
		return false
	if not equipar(j):        # false = slots cheios, nada é cobrado
		return false
	dinheiro -= preco
	return true


func preco_item_vida() -> int:
	return preco_final(PRECO_VIDA_BASE + compras_vida * PASSO_PRECO_ITEM)


func preco_item_forca() -> int:
	return preco_final(PRECO_FORCA_BASE + compras_forca * PASSO_PRECO_ITEM)


func comprar_item_vida() -> bool:
	if not pagar(preco_item_vida()):
		return false
	compras_vida += 1
	aumentar_vida_jogador()
	return true


func comprar_item_forca() -> bool:
	if not pagar(preco_item_forca()):
		return false
	compras_forca += 1
	aumentar_forca_jogador()
	return true


# Catálogo de Jokers à venda (lê a pasta, igual a obter_inimigos).
func obter_jokers() -> Array[JokerData]:
	var todos: Array[JokerData] = []
	var dir := DirAccess.open(PASTA_JOKERS)
	if dir == null:
		push_error("Não foi possível abrir a pasta de jokers.")
		return todos

	dir.list_dir_begin()
	var arquivo := dir.get_next()
	while arquivo != "":
		if not dir.current_is_dir() and arquivo.ends_with(".tres"):
			var j := load(PASTA_JOKERS + arquivo) as JokerData
			if j != null:
				todos.append(j)
		arquivo = dir.get_next()
	dir.list_dir_end()
	return todos


# Sorteia ofertas sem repetir Jokers que você já tem equipados.
func sortear_jokers(qtd: int) -> Array[JokerData]:
	var pool: Array[JokerData] = []
	for j in obter_jokers():
		if not _tem_joker(j.id):
			pool.append(j)
	pool.shuffle()

	var ofertas: Array[JokerData] = []
	for i in mini(qtd, pool.size()):
		ofertas.append(pool[i])
	return ofertas


func _tem_joker(id) -> bool:
	for s in slots:
		if s.id == id:
			return true
	return false



func nova_run() -> void:
	ato_atual = Ato.ATO_1
	origem_mapa = OrigemMapa.NOVO_ATO
	dialogo_pos_boss_pendente = false

	mapa = GeradorMapa.gerar(randi())
	#no_atual = 0
	#dinheiro = 0
	#slots.clear()
	get_tree().change_scene_to_file(CENA_MAPA)
	multiplicador_dano = 1.0
	multiplicador_vida = 1.0
	vida_atual = vida_maxima_jogador()	
	#slots.clear()
	#cartas_extras.clear()
	compras_vida = 0
	compras_forca = 0


func entrar_no(no: NoMapa) -> void:
	no_atual = no.id
	match no.tipo:
		NoMapa.Tipo.LOJA:
			get_tree().change_scene_to_file(CENA_LOJA)
		_:
			tipo_batalha = no.tipo
			params_batalha = PARAMS[no.tipo]
			iniciar_fase()                         # novo
			get_tree().change_scene_to_file(CENA_BATALHA)

func fim_batalha(vitoria: bool, maos_jogadas: int = 99) -> void:   # parâmetro novo
	if not vitoria or tipo_batalha == NoMapa.Tipo.BOSS:
		get_tree().change_scene_to_file(CENA_INICIO)
		return
	mapa[no_atual].visitado = true
	dinheiro += params_batalha["recompensa"]
	dinheiro += bonus_moedas({"maos_jogadas": maos_jogadas})   # novo
	
	origem_mapa = OrigemMapa.RETORNO_EVENTO
	get_tree().change_scene_to_file(CENA_MAPA)


func sair_da_loja() -> void:
	mapa[no_atual].visitado = true   # libera os vizinhos da loja
	get_tree().change_scene_to_file(CENA_MAPA)


func escala_inimigos() -> float:
	return pow(ESCALA_POR_LOOP, loop)   # 1.0, 1.15, 1.32, 1.52...

func proximo_loop() -> void:
	loop += 1
	melhor_loop = maxi(melhor_loop, loop)
	mapa = GeradorMapa.gerar(randi())  
	no_atual = 0
	origem_mapa = OrigemMapa.NOVO_ATO
	get_tree().change_scene_to_file(CENA_MAPA)

func encerrar_sequencia() -> int:
	var pontuacao := loop
	loop = 0
	return pontuacao

func avancar_ato() -> void:
	if ato_atual < Ato.ATO_3:
		ato_atual += 1

func fim_boss() -> void:
	dialogo_pos_boss_pendente = true
	origem_mapa = OrigemMapa.VITORIA_BOSS
	get_tree().change_scene_to_file(CENA_MAPA)
