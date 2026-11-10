class_name EfeitoAlgoritmoOtimizado
extends JokerEfeito

func bonus_moedas_fim_fase(ctx: Dictionary) -> int:
	var maos: int = ctx.get("maos_jogadas", 99)
	return maxi(0, 6 - maos) * 3
