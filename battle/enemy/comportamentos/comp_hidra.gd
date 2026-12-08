class_name CompHidra
extends EnemyComportamento

const CABECAS_INICIAIS := 3
const CABECAS_MAX := 5
const CURA_POR_CABECA := 8

var cabecas := CABECAS_INICIAIS
var _vida_ultimo_turno := -1

func ao_iniciar_batalha(inimigo: Control, ctx: Dictionary) -> void:
	cabecas = CABECAS_INICIAIS
	_vida_ultimo_turno = inimigo._vida
	atualizar_intencao(inimigo, ctx)

func atualizar_intencao(inimigo: Control, _ctx: Dictionary) -> void:
	var queimando: bool = inimigo.status.queima_turnos > 0
	var ferida: bool = _vida_ultimo_turno > 0 and inimigo._vida < _vida_ultimo_turno

	if ferida and not queimando:
		var novas := mini(cabecas + 1, CABECAS_MAX)
		inimigo.definir_intencao("Regenerar + Cabeça (%d×%d)" % [novas, inimigo.ataque])
	elif queimando:
		inimigo.definir_intencao("Cauterizada! Atacar (%d×%d)" % [cabecas, inimigo.ataque])
	else:
		inimigo.definir_intencao("Mordida Múltipla (%d×%d)" % [cabecas, inimigo.ataque])

func ao_fim_jogada_jogador(inimigo: Control, ctx: Dictionary) -> void:
	atualizar_intencao(inimigo, ctx)

func ao_agir(inimigo: Control, jogador: Control, ctx: Dictionary) -> bool:
	var queimando: bool = inimigo.status.queima_turnos > 0
	var ferida: bool = _vida_ultimo_turno > 0 and inimigo._vida < _vida_ultimo_turno

	if ferida and not queimando:
		if cabecas < CABECAS_MAX:
			cabecas += 1
			inimigo._mostrar_texto_flutuante("+1 Cabeça! (%d)" % cabecas, Color(1.0, 0.78, 0.2))
		inimigo.curar(CURA_POR_CABECA * cabecas)

	var dano_por_cabeca: int = inimigo.ataque
	if inimigo.status.fraco:
		dano_por_cabeca = int(dano_por_cabeca * inimigo.status.fator_fraco)
		inimigo.status.fraco = false

	for i in range(cabecas):
		if not is_instance_valid(jogador) or jogador._vida <= 0:
			break
		inimigo.animar_ataque(18.0)
		await inimigo.get_tree().create_timer(0.12).timeout
		jogador.receber_dano(Entity.DamageInfo.new(Entity.TipoDano.FISICO, dano_por_cabeca))
		await inimigo.get_tree().create_timer(0.12).timeout

	_vida_ultimo_turno = inimigo._vida
	atualizar_intencao(inimigo, ctx)
	return false
