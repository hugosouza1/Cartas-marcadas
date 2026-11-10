class_name EfeitoGarbageCollector
extends JokerEfeito

func ao_descartar(cartas: Array, ctx: Dictionary) -> void:
	var inimigo = ctx.get("inimigo")
	if inimigo:
		inimigo.receber_dano(cartas.size() * 2.0)
