class_name EfeitoOverclockNucleo
extends JokerEfeito

func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	if naipe != &"fogo":
		return
	var inimigo = ctx.get("inimigo")
	if inimigo == null:
		return
	inimigo.receber_dano(ctx.get("dano_bruto", 10.0))   # burst
	inimigo.queimar(5.0, 3)                              # dano por turno, turnos
