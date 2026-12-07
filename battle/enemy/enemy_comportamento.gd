class_name EnemyComportamento
extends Resource

# Classe base para habilidades e padrões de turno dos inimigos.
# Cada inimigo sobrescreve apenas os ganchos que usar.
#
# ctx traz: "batalha", "inimigo", "jogador", "turno", "estrutura", "dano", "eh_chefe".

# Chamado quando o inimigo entra na batalha (ex: ganha armadura inicial, avisa intenção)
func ao_iniciar_batalha(inimigo: Control, ctx: Dictionary) -> void:
	atualizar_intencao(inimigo, ctx)

# Define o que o inimigo pretende fazer no próximo turno e atualiza o texto de intenção na UI
func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	inimigo.definir_intencao("Atacar (%d)" % inimigo.ataque)

# Executa a ação do turno do inimigo.
# Se retornar false, substitui o ataque padrão de battle.gd (ex: inimigo usou uma habilidade no lugar de bater).
func ao_agir(_inimigo: Control, _jogador: Control, _ctx: Dictionary) -> bool:
	return true

# Modifica ou reage ao dano antes de ser aplicado (ex: armadura, resistência a uma estrutura)
func ao_receber_dano(_inimigo: Control, dano: int, _ctx: Dictionary) -> int:
	return dano
	
# Chamado após o jogador jogar uma mão (ex: contra-ataque se usou Hash, ganha força a cada turno)
func ao_fim_jogada_jogador(_inimigo: Control, _ctx: Dictionary) -> void:
	pass
