class_name EfeitoBsod
extends JokerEfeito

# true = executa o deus
func ao_vida_inimigo(vida_atual: float, vida_max: float, ctx: Dictionary) -> bool:
	var limite := 0.03 if ctx.get("eh_chefe", false) else 0.10
	return vida_atual / vida_max < limite
