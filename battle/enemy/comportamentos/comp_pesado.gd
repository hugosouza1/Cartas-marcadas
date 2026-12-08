class_name CompPesado
extends EnemyComportamento

func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	if inimigo.turno_atual % 2 == 0:
		inimigo.definir_intencao("Carregando...")
	else:
		inimigo.definir_intencao("Golpe Pesado (%d)" % int(inimigo.ataque * 2.5))

func ao_agir(inimigo: Control, jogador: Control, ctx: Dictionary) -> bool:
	var carregando: bool = inimigo.turno_atual % 2 == 0
	inimigo.turno_atual += 1
	atualizar_intencao(inimigo, ctx)

	if carregando:
		return false

	var dano := int(inimigo.ataque * 2.5)

	if inimigo.status.fraco:
		dano = int(dano * inimigo.status.fator_fraco)
		inimigo.status.fraco = false

	jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.FISICO, dano))
	return false
