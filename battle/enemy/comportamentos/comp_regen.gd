class_name CompRegen
extends EnemyComportamento

func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	inimigo.definir_intencao("Atacar (%d) + Regen" % inimigo.ataque)

func ao_fim_jogada_jogador(inimigo: Control, _ctx: Dictionary) -> void:
	if inimigo.status.queima_turnos <= 0:
		inimigo.curar(5)
