# ======================================================================
# COLE ESTE BLOCO NO run.gd (por exemplo, logo antes de "func nova_run()")
# ======================================================================

# --- Loja: preços e regras ---
const PRECO_CARTA := 15
const PRECO_REROLL := 5
const PRECO_VIDA_BASE := 30
const PRECO_FORCA_BASE := 40
const PASSO_PRECO_ITEM := 10          # cada compra do mesmo item encarece em +10
const BONUS_VIDA := 1.20              # +20% de vida máxima por compra
const BONUS_FORCA := 1.15             # +15% de dano por compra
const PASTA_JOKERS := "res://joker/dados/"   # AJUSTE: pasta dos .tres de JokerData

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


# ======================================================================
# ALTERAÇÕES EM FUNÇÕES QUE JÁ EXISTEM
# ======================================================================

# 1) preco_final: usar _efeitos() (Joker sem efeito quebrava a loja)
func preco_final(preco: int) -> int:
	var p := preco
	for j in _efeitos():
		p = j.efeito.preco_loja(p)
	return p


# 2) equipar: Joker sem efeito quebrava no duplicate()
func equipar(j: JokerData) -> bool:
	if slots.size() >= MAX_SLOTS:
		return false
	var copia := j.duplicate()
	if j.efeito:
		copia.efeito = j.efeito.duplicate()
	slots.append(copia)
	return true


# 3) usar as constantes novas nos bônus
#    aumentar_vida_jogador():  multiplicador_vida *= BONUS_VIDA    (era 1.20)
#    aumentar_forca_jogador(): multiplicador_dano *= BONUS_FORCA   (era 1.15)

# 4) em nova_run(), zerar os contadores de preço dos itens:
#    compras_vida = 0
#    compras_forca = 0
