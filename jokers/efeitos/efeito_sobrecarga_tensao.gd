# efeito_sobrecarga_tensao.gd
class_name EfeitoSobrecargaTensao
extends JokerEfeito

func ao_mao_pura(naipe: StringName, ctx: Dictionary) -> void:
	if naipe != &"raio":
		return
	pedir_status(ctx, ctx.get("inimigo"), &"atrasar", {"rodadas": 1})
