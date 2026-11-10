class_name EfeitoMemoryLeak
extends JokerEfeito

var acumulado := 0.0

func ao_iniciar_fase(ctx: Dictionary) -> void:
	acumulado = 0.0

func ao_jogar_mao(ctx: Dictionary) -> void:
	acumulado += ctx.get("mao_restante", []).size() * 0.1

func modificar_dano_bruto(dano: float, ctx: Dictionary) -> float:
	return dano * (1.0 + acumulado)
