# efeito_ciclone.gd
class_name EfeitoCiclone
extends JokerEfeito

func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	if naipe != &"vento":
		return
	pedir_status(ctx, ctx.get("inimigo"), &"enfraquecer")
