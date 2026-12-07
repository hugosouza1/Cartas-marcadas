class_name CompCurandeiro
extends EnemyComportamento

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
