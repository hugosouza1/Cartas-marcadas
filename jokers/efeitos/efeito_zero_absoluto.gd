# efeito_zero_absoluto.gd
class_name EfeitoZeroAbsoluto
extends JokerEfeito

func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	if naipe != &"gelo":
		return
	pedir_status(ctx, ctx.get("inimigo"), &"congelar", {"turnos": 1})
