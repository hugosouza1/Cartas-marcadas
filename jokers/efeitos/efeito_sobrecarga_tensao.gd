class_name EfeitoSobrecargaTensao
extends JokerEfeito

func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	if naipe != &"raio":
		return
	var inimigo = ctx.get("inimigo")
	if inimigo:
		inimigo.atrasar_ataque(1)
