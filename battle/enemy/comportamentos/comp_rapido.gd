class_name CompRapido
extends EnemyComportamento

func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	inimigo.definir_intencao("Ataque Duplo (%d + %d)" % [inimigo.ataque, inimigo.ataque])

func ao_agir(inimigo: Control, jogador: Control, ctx: Dictionary) -> bool:
	inimigo.turno_atual += 1

	var dano: int = inimigo.ataque

	if inimigo.status.fraco:
		dano = int(dano * inimigo.status.fator_fraco)
		inimigo.status.fraco = false

	jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.FISICO, dano))
	jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.FISICO, dano))

	atualizar_intencao(inimigo, ctx)
	return false
