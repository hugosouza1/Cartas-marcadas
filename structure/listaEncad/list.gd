class_name ListaEncadeada
extends RefCounted

static func calcular(cartas: Array[CardData]) -> Dictionary:
	var resultado_cartas := {}
	var dano_total := 0

	var sequencia := 0

	var sequencias: Array[Array] = []
	var sequencia_atual: Array[CardData] = []

	for i in cartas.size():
		if i > 0 and cartas[i].valor == cartas[i - 1].valor + 1:
			sequencia += 1
			sequencia_atual.append(cartas[i])
		else:
			sequencia = 0
			sequencia_atual = [cartas[i]]

		var dano_carta := cartas[i].valor * (1 + sequencia)
		dano_total += dano_carta

		resultado_cartas[i] = {
			"carta": cartas[i],
			"sequencia": sequencia,
			"dano_carta": dano_carta
		}

		if i == cartas.size() - 1 \
				or cartas[i + 1].valor != cartas[i].valor + 1:
			sequencias.append(sequencia_atual.duplicate())

	var maior_sequencia := 0
	var cartas_validas: Array[CardData] = []

	for seq in sequencias:
		if seq.size() > maior_sequencia:
			maior_sequencia = seq.size()
			cartas_validas = seq.duplicate()
		elif seq.size() == maior_sequencia:
			cartas_validas.append_array(seq)

	return {
		"cartas": resultado_cartas,
		"dano_total": dano_total,
		"cartas_validas": cartas_validas
	}
