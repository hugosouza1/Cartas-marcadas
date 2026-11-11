class_name JokerEfeito
extends Resource

# Classe base dos efeitos dos Jokers.
# Cada Joker sobrescreve só os ganchos que usa; o resto fica neutro.
#
# ctx é um Dictionary com o que a situação oferece. Leia sempre com
# ctx.get("chave", padrao) para não dar erro se a chave não vier.
# Chaves sugeridas: "inimigo", "heroi", "eh_chefe", "cartas", "mao_restante",
# "maos_jogadas", "naipe", "estrutura" (&"hash" ou &"lista"), "dinheiro".

# --- Início / fim de fase ---

# Resetar estado temporário (Deadlock "já usou", acumulador do Memory Leak...)
func ao_iniciar_fase(ctx: Dictionary) -> void: pass

# Algoritmo Otimizado: devolve moedas extras (use ctx.get("maos_jogadas", 0)).
func bonus_moedas_fim_fase(ctx: Dictionary) -> int: return 0

# --- Jogada ---

# Chamado ao jogar uma mão, antes do cálculo (Memory Leak lê as cartas guardadas).
func ao_jogar_mao(ctx: Dictionary) -> void: pass

# Multiplica/soma o dano bruto. Hash (Colisão de Endereçamento) e
# Lista (Ponteiro de Salto Crítico) usam este. ctx traz "cartas" e "estrutura".
func modificar_dano_bruto(dano: float, ctx: Dictionary) -> float: return dano

# Mão com um único naipe. naipe: &"fogo", &"gelo", &"raio" ou &"vento".
# Os 4 elementais (Overclock, Zero Absoluto, Sobrecarga, Ciclone) usam este.
func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void: pass

# Garbage Collector: cartas descartadas viram dano direto no deus.
func ao_descartar(cartas: Array, ctx: Dictionary) -> void: pass

# --- Inimigo ---

# Deadlock: devolva false para CANCELAR o ataque do deus.
func ao_ataque_inimigo(ctx: Dictionary) -> bool: return true

# BSOD: chamado quando a vida do deus muda. Devolva true para executá-lo.
# Use ctx.get("eh_chefe", false) para escolher 10% ou 3%.
func ao_vida_inimigo(vida_atual: float, vida_max: float, ctx: Dictionary) -> bool:
	return false

# --- Loja ---

# Open Source: 25% de desconto.
func preco_loja(preco: int) -> int: return preco

# Open Source: rerolls gratuitos por loja.
func rerolls_gratis() -> int: return 0


# Hash: altera o módulo da tabela.
func modificar_modulo(m: int) -> int: return m


# Pede à batalha que aplique um status (a batalha guarda e consome).
func pedir_status(ctx: Dictionary, alvo: Object, tipo: StringName, dados: Dictionary = {}) -> void:
	Run.dbg("status pedido: %s em %s" % [tipo, alvo])
	var lista: Array = ctx.get("status", [])
	lista.append({"alvo": alvo, "tipo": tipo, "dados": dados})
	ctx["status"] = lista
