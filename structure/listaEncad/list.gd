class_name ListaEncadeada
extends RefCounted

static func calcular(cartas: Array[CardData]) -> int:
	var dano := 0
	var sequencia := 0
	for i in cartas.size():
		if i > 0 and cartas[i].valor == cartas[i - 1].valor + 1:
			sequencia += 1
		else:
			sequencia = 0
		dano += cartas[i].valor * (1 + sequencia)
	return dano
