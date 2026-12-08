class_name CompDemeter
extends EnemyComportamento

enum Estacao {
	INVERNO,
	PRIMAVERA,
	VERAO,
	OUTONO,
}

var estacao_atual: Estacao = Estacao.INVERNO

func ao_iniciar_batalha(inimigo: Control, ctx: Dictionary) -> void:
	estacao_atual = Estacao.INVERNO
	_aplicar_afinidade_estacao(inimigo)
	atualizar_intencao(inimigo, ctx)

func _aplicar_afinidade_estacao(inimigo: Control) -> void:
	inimigo.resistencia_fogo = 1.0
	inimigo.resistencia_gelo = 1.0
	inimigo.resistencia_vento = 1.0
	inimigo.resistencia_raio = 1.0

	match estacao_atual:
		Estacao.INVERNO:
			inimigo.resistencia_gelo = 0.5
			inimigo.resistencia_fogo = 1.5
		Estacao.PRIMAVERA:
			inimigo.resistencia_vento = 0.5
			inimigo.resistencia_raio = 1.5
		Estacao.VERAO:
			inimigo.resistencia_fogo = 0.5
			inimigo.resistencia_gelo = 1.5
		Estacao.OUTONO:
			inimigo.resistencia_raio = 0.5
			inimigo.resistencia_vento = 1.5

func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	match estacao_atual:
		Estacao.INVERNO:
			inimigo.definir_intencao("[Inverno] Geada + Escudo (%d)" % inimigo.ataque)
		Estacao.PRIMAVERA:
			inimigo.definir_intencao("[Primavera] Florescer + Cura (%d)" % inimigo.ataque)
		Estacao.VERAO:
			inimigo.definir_intencao("[Verão] Calor Escaldante (%d)" % int(inimigo.ataque * 1.4))
		Estacao.OUTONO:
			inimigo.definir_intencao("[Outono] Vento Murchante (%d)" % inimigo.ataque)

func ao_agir(inimigo: Control, jogador: Control, ctx: Dictionary) -> bool:
	var dano_base: int = inimigo.ataque
	if inimigo.status.fraco:
		dano_base = int(dano_base * inimigo.status.fator_fraco)
		inimigo.status.fraco = false

	inimigo.animar_ataque(20.0)

	match estacao_atual:
		Estacao.INVERNO:
			inimigo.adicionar_armadura(12)
			jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.GELO, dano_base))
			if jogador.has_method("congelar"):
				jogador.congelar(1)
		Estacao.PRIMAVERA:
			inimigo.curar(15)
			jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.VENTO, dano_base))
		Estacao.VERAO:
			var dano_verao := int(dano_base * 1.4)
			jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.FOGO, dano_verao))
			if jogador.has_method("adicionar_queimadura"):
				jogador.adicionar_queimadura(4, 2)
		Estacao.OUTONO:
			jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.RAIO, dano_base))
			if jogador.has_method("enfraquecer_proximo_ataque"):
				jogador.enfraquecer_proximo_ataque(0.6)

	estacao_atual = ((estacao_atual + 1) % 4) as Estacao
	_aplicar_afinidade_estacao(inimigo)
	atualizar_intencao(inimigo, ctx)
	return false
