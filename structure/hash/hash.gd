class_name HashCalc
extends RefCounted

# Todas as cartas armazenadas no mesmo endereço participam
# da colisão, independentemente de seus valores.
static func calcular(trilhos_cartas: Dictionary) -> Dictionary:
	var resultado_trilhos := {}
	var cartas_validas: Array[CardData] = []
	var dano_total_geral := 0

	for chave in trilhos_cartas.keys():
		var cartas_no_trilho: Array[CardData] = trilhos_cartas[chave]

		var cartas_colisao: Array[CardData] = []

		# Uma colisão acontece quando mais de uma carta
		# está armazenada no mesmo endereço.
		if cartas_no_trilho.size() > 1:
			cartas_colisao.assign(cartas_no_trilho)
			cartas_validas.append_array(cartas_colisao)

		var dano_trilho := 0

		for carta in cartas_colisao:
			dano_trilho += carta.valor

		dano_total_geral += dano_trilho

		resultado_trilhos[chave] = {
			"todas_cartas": cartas_no_trilho,
			"tem_colisao": not cartas_colisao.is_empty(),
			"cartas_colisao": cartas_colisao,
			"dano_trilho": dano_trilho
		}

	return {
		"trilhos": resultado_trilhos,
		"dano_total": dano_total_geral,
		"cartas_validas": cartas_validas
	}
