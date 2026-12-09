class_name CompZeus
extends EnemyComportamento

const DANO_RAIO_INICIAL := 15
const AUMENTO_RAIO := 10

const DANO_OCEANO := 30
const ARMADURA_OCEANO := 50

const LIMIAR_TEMPESTADE := 0.5

var dano_raio := DANO_RAIO_INICIAL
var turno_ciclo := 0

var tempestade_pendente := false
var tempestade_invocada := false


func ao_iniciar_batalha(inimigo: Control, ctx: Dictionary) -> void:
	dano_raio = DANO_RAIO_INICIAL
	turno_ciclo = 0

	tempestade_pendente = false
	tempestade_invocada = false

	atualizar_intencao(inimigo, ctx)


func _verificar_tempestade(inimigo: Control) -> void:
	if tempestade_invocada:
		return

	var limite_vida :int = inimigo._vida_max * LIMIAR_TEMPESTADE

	if inimigo._vida <= limite_vida:
		tempestade_pendente = true


func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	_verificar_tempestade(inimigo)

	if tempestade_pendente:
		inimigo.definir_intencao(
			"Invocar Tempestade (Vulnerabilidade elétrica)"
		)
		return

	if turno_ciclo % 3 == 2:
		inimigo.definir_intencao(
			"Chamado do Oceano (30 dano + 50 armadura)"
		)
	else:
		inimigo.definir_intencao(
			"Raio (%d dano)" % dano_raio
		)


func ao_fim_jogada_jogador(inimigo: Control, ctx: Dictionary) -> void:
	# Verifica se o jogador reduziu Zeus a 50% de vida.
	atualizar_intencao(inimigo, ctx)


func ao_agir(inimigo: Control, jogador: Control, ctx: Dictionary) -> bool:
	_verificar_tempestade(inimigo)

	# A tempestade interrompe a sequência normal de ações.
	if tempestade_pendente:
		await _invocar_tempestade(inimigo, jogador)
		atualizar_intencao(inimigo, ctx)
		return false

	# Duas utilizações de Raio para cada Chamado do Oceano.
	if turno_ciclo % 3 == 2:
		await _chamado_do_oceano(inimigo, jogador)
	else:
		await _raio(inimigo, jogador)

	turno_ciclo += 1

	atualizar_intencao(inimigo, ctx)
	return false


func _calcular_dano(inimigo: Control, dano: int) -> int:
	if inimigo.status.fraco:
		dano = int(dano * inimigo.status.fator_fraco)
		inimigo.status.fraco = false

	return dano


func _raio(inimigo: Control, jogador: Control) -> void:
	var dano := _calcular_dano(inimigo, dano_raio)

	inimigo.animar_ataque_contra(jogador)

	await inimigo.get_tree().create_timer(0.12).timeout

	jogador.receber_dano(
		Entity.DamageInfo.new(Entity.TipoDano.RAIO, dano)
	)

	# O próximo Raio será 10 pontos mais forte.
	dano_raio += AUMENTO_RAIO


func _chamado_do_oceano(inimigo: Control, jogador: Control) -> void:
	inimigo.animar_ataque_contra(jogador)

	# Recupera a defesa utilizando o domínio de Poseidon.
	inimigo.adicionar_armadura(ARMADURA_OCEANO)

	# Remove completamente a queimadura de Zeus.
	inimigo.status.queima_dano = 0
	inimigo.status.queima_turnos = 0
	inimigo._atualizar_status()

	var dano := _calcular_dano(inimigo, DANO_OCEANO)

	await inimigo.get_tree().create_timer(0.12).timeout

	jogador.receber_dano(
		Entity.DamageInfo.new(Entity.TipoDano.FISICO, dano)
	)


func _invocar_tempestade(inimigo: Control, jogador: Control) -> void:
	tempestade_pendente = false
	tempestade_invocada = true

	inimigo.animar_ataque()

	# Entity utiliza resistência como multiplicador de dano.
	# Portanto, dobrar o multiplicador significa receber
	# o dobro de dano elétrico.
	jogador.resistencia_raio *= 2.0

	inimigo._mostrar_texto_flutuante(
		"Tempestade Invocada!",
		Color(0.5, 0.8, 1.0)
	)

	await inimigo.get_tree().create_timer(0.3).timeout
