class_name CompEscudo
extends EnemyComportamento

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
