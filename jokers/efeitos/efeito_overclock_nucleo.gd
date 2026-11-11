# efeito_overclock_nucleo.gd
class_name EfeitoOverclockNucleo
extends JokerEfeito

const BURST := 1.0   # dano extra = dano_bruto x BURST

func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	if naipe != &"fogo":
		return
	var inimigo = ctx.get("inimigo")
	if inimigo == null:
		return
	inimigo.receber_dano(int(ctx.get("dano_bruto", 10) * BURST))
	pedir_status(ctx, inimigo, &"queimar", {"dano": 5, "turnos": 3})
