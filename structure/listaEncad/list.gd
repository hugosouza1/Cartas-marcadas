class_name ListaEncadeada
extends RefCounted

# A Lista considera a maior progressão aritmética encontrada.
# A diferença entre os valores deve ser constante; não há bônus de dano
# pela posição da carta na sequência.
static func calcular(cartas: Array[CardData]) -> Dictionary:
	var ordenadas: Array[CardData] = cartas.duplicate()
	ordenadas.sort_custom(func(a: CardData, b: CardData):
		if a.valor != b.valor:
			return a.valor < b.valor
		return a.naipe < b.naipe
	)

	var cartas_validas: Array[CardData] = []

	if ordenadas.size() == 1:
		cartas_validas.append(ordenadas[0])
	else:
		for i in range(ordenadas.size()):
			for j in range(i + 1, ordenadas.size()):
				var passo := ordenadas[j].valor - ordenadas[i].valor
				if passo <= 0:
					continue

				var sequencia: Array[CardData] = [
					ordenadas[i],
					ordenadas[j]
				]
				var ultimo_indice := j
				var proximo_valor := ordenadas[j].valor + passo

				while true:
					var indice_encontrado := -1
					for k in range(ultimo_indice + 1, ordenadas.size()):
						if ordenadas[k].valor == proximo_valor:
							indice_encontrado = k
							break

					if indice_encontrado == -1:
						break

					sequencia.append(ordenadas[indice_encontrado])
					ultimo_indice = indice_encontrado
					proximo_valor += passo

				if sequencia.size() > cartas_validas.size():
					cartas_validas = sequencia

	# Uma única carta ainda pode formar um feitiço de rank 1.
	if cartas_validas.is_empty() and not ordenadas.is_empty():
		cartas_validas.append(ordenadas[0])

	var dano_total := 0
	for carta in cartas_validas:
		dano_total += carta.valor

	return {
		"cartas_validas": cartas_validas,
		"dano_total": dano_total
	}
