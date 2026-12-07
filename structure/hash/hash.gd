
class_name HashCalc
extends RefCounted

static func calcular(trilhos_cartas: Dictionary) -> Dictionary:
	var resultado_trilhos := {}
	var cartas_validas: Array[CardData] = []
	var dano_total_geral := 0.0

	for chave in trilhos_cartas.keys():
		var cartas_no_trilho: Array[CardData] = trilhos_cartas[chave]

		var dano_trilho := 0.0
		var tem_colisao := cartas_no_trilho.size() > 1

		for c in cartas_no_trilho:
			var dano_carta := float(c.valor)

			if tem_colisao:
				dano_carta *= 1.5

			cartas_validas.append(c)
			dano_trilho += dano_carta

		dano_total_geral += dano_trilho

		resultado_trilhos[chave] = {
			"todas_cartas": cartas_no_trilho,
			"tem_colisao": tem_colisao,
			"dano_trilho": dano_trilho
		}

	return {
		"trilhos": resultado_trilhos,
		"dano_total": dano_total_geral,
		"cartas_validas": cartas_validas
	}
