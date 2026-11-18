class_name GraphGenerator
extends RefCounted

const MAX_ARESTAS := 3

const CENTROS := {
	CardData.Naipe.FOGO: Vector2(0.25, 0.25),
	CardData.Naipe.GELO: Vector2(0.75, 0.25),
	CardData.Naipe.VENTO: Vector2(0.25, 0.75),
	CardData.Naipe.RAIO: Vector2(0.75, 0.75),
}

const RAIO_REGIAO := 0.16
const DISTANCIA_MINIMA := 0.055
const MARGEM := 0.08

var rng := RandomNumberGenerator.new()


func gerar(fogo: int, gelo: int, vento: int, raio: int) -> Dictionary:
	rng.randomize()

	var nos: Array[int] = []
	var posicoes: Array[Vector2] = []
	var arestas: Array[Vector2i] = []

	var grupos := {
		CardData.Naipe.FOGO: [],
		CardData.Naipe.GELO: [],
		CardData.Naipe.VENTO: [],
		CardData.Naipe.RAIO: [],
	}

	var contagem := {
		CardData.Naipe.FOGO: fogo,
		CardData.Naipe.GELO: gelo,
		CardData.Naipe.VENTO: vento,
		CardData.Naipe.RAIO: raio,
	}

	# Criar os vértices e suas posições.
	for elemento in contagem:
		for i in range(contagem[elemento]):
			var indice := nos.size()

			nos.append(elemento)
			grupos[elemento].append(indice)
			posicoes.append(_gerar_posicao(elemento, posicoes))

	# Controlar o grau de cada vértice.
	var graus: Array[int] = []
	graus.resize(nos.size())
	graus.fill(0)

	# Primeira etapa: conectar vértices do mesmo elemento.
	for elemento in grupos:
		var grupo: Array = grupos[elemento]
		_conectar_grupo(grupo, arestas, graus)

	# Segunda etapa: conectar os componentes do grafo.
	_conectar_componentes(nos.size(), arestas, graus)

	return {
		"nos": nos,
		"arestas": arestas,
		"posicoes": posicoes,
	}


func _conectar_grupo(
	grupo: Array,
	arestas: Array[Vector2i],
	graus: Array[int]
) -> void:
	if grupo.size() < 2:
		return

	grupo.shuffle()

	# Dois vértices formam uma única conexão.
	if grupo.size() == 2:
		_adicionar_aresta(grupo[0], grupo[1], arestas, graus)
		return

	# Três ou mais vértices formam um ciclo.
	for i in range(grupo.size()):
		var atual: int = grupo[i]
		var proximo: int = grupo[(i + 1) % grupo.size()]

		_adicionar_aresta(atual, proximo, arestas, graus)


func _conectar_componentes(
	total_nos: int,
	arestas: Array[Vector2i],
	graus: Array[int]
) -> void:
	while true:
		var componentes := _obter_componentes(total_nos, arestas)

		if componentes.size() <= 1:
			return

		var possibilidades: Array[Vector2i] = []

		# Procurar conexões entre componentes diferentes.
		for i in range(componentes.size()):
			for j in range(i + 1, componentes.size()):
				for a in componentes[i]:
					for b in componentes[j]:
						if graus[a] < MAX_ARESTAS \
								and graus[b] < MAX_ARESTAS:
							possibilidades.append(Vector2i(a, b))

		# Não há mais conexões possíveis.
		if possibilidades.is_empty():
			return

		possibilidades.shuffle()
		var escolhida := possibilidades[0]

		_adicionar_aresta(
			escolhida.x,
			escolhida.y,
			arestas,
			graus
		)


func _obter_componentes(
	total_nos: int,
	arestas: Array[Vector2i]
) -> Array[Array]:
	var visitados: Array[bool] = []
	visitados.resize(total_nos)
	visitados.fill(false)

	var componentes: Array[Array] = []

	for inicio in range(total_nos):
		if visitados[inicio]:
			continue

		var componente: Array[int] = []
		var fila: Array[int] = [inicio]
		visitados[inicio] = true

		while not fila.is_empty():
			var atual: int = fila.pop_front()
			componente.append(atual)

			for aresta in arestas:
				var vizinho := -1

				if aresta.x == atual:
					vizinho = aresta.y
				elif aresta.y == atual:
					vizinho = aresta.x

				if vizinho >= 0 and not visitados[vizinho]:
					visitados[vizinho] = true
					fila.append(vizinho)

		componentes.append(componente)

	return componentes


func _adicionar_aresta(
	a: int,
	b: int,
	arestas: Array[Vector2i],
	graus: Array[int]
) -> void:
	if a == b:
		return

	if graus[a] >= MAX_ARESTAS or graus[b] >= MAX_ARESTAS:
		return

	for aresta in arestas:
		if (aresta.x == a and aresta.y == b) \
				or (aresta.x == b and aresta.y == a):
			return

	arestas.append(Vector2i(a, b))
	graus[a] += 1
	graus[b] += 1


func _gerar_posicao(
	elemento: int,
	existentes: Array[Vector2]
) -> Vector2:
	var centro: Vector2 = CENTROS[elemento]

	for tentativa in range(30):
		var angulo := rng.randf_range(0.0, TAU)
		var distancia := sqrt(rng.randf()) * RAIO_REGIAO

		var posicao := centro + Vector2(
			cos(angulo) * distancia,
			sin(angulo) * distancia
		)

		posicao.x = clampf(posicao.x, MARGEM, 1.0 - MARGEM)
		posicao.y = clampf(posicao.y, MARGEM, 1.0 - MARGEM)

		var muito_proxima := false

		for outra in existentes:
			if posicao.distance_to(outra) < DISTANCIA_MINIMA:
				muito_proxima = true
				break

		if not muito_proxima:
			return posicao

	return centro + Vector2(
		rng.randf_range(-RAIO_REGIAO, RAIO_REGIAO),
		rng.randf_range(-RAIO_REGIAO, RAIO_REGIAO)
	)
