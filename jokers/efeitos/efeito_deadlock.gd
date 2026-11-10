class_name EfeitoDeadlock
extends JokerEfeito

var usado := false
var turnos_pela_metade := 0

func ao_iniciar_fase(ctx: Dictionary) -> void:
	usado = false
	turnos_pela_metade = 0

# false = cancela o ataque do deus
func ao_ataque_inimigo(ctx: Dictionary) -> bool:
	if usado:
		return true
	usado = true
	turnos_pela_metade = 2
	ctx["turnos_seguidos"] = 2   # a batalha precisa dar 2 turnos seguidos ao jogador
	return false

func ao_jogar_mao(ctx: Dictionary) -> void:
	if turnos_pela_metade > 0:
		ctx["multiplicador_dano"] = ctx.get("multiplicador_dano", 1.0) * 0.5
		turnos_pela_metade -= 1
