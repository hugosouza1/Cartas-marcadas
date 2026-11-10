class_name EfeitoZeroAbsoluto
extends JokerEfeito

func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	if naipe != &"gelo":
		return
	var inimigo = ctx.get("inimigo")
	if inimigo:
		inimigo.congelar(1)
