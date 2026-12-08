class_name CompBerserker
extends EnemyComportamento

func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	if inimigo.turno_atual % 3 == 2:
		inimigo.definir_intencao("Fúria (%d)" % int(inimigo.ataque * 3))
	else:
		inimigo.definir_intencao("Atacar (%d)" % inimigo.ataque)

func ao_agir(inimigo: Control, jogador: Control, ctx: Dictionary) -> bool:
	var furia: bool = inimigo.turno_atual % 3 == 2
	inimigo.turno_atual += 1
	atualizar_intencao(inimigo, ctx)

	if not furia:
		return true

	var dano := int(inimigo.ataque * 3)

	if inimigo.status.fraco:
		dano = int(dano * inimigo.status.fator_fraco)
		inimigo.status.fraco = false

	jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.FISICO, dano))
	return false
