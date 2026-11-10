class_name EfeitoCiclone
extends JokerEfeito

func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	if naipe != &"vento":
		return
	var inimigo = ctx.get("inimigo")
	if inimigo:
		inimigo.enfraquecer_proximo_ataque(0.5)
