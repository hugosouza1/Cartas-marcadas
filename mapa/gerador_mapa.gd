
class_name GeradorMapa

const ANEIS := 6
const ESPACO := 220.0

const TESTAR_BOSS := false

static func gerar(seed: int) -> Array[NoMapa]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed

	var nos: Array[NoMapa] = []

	#var inicio := _novo_no(nos, NoMapa.Tipo.INICIO, Vector2.ZERO)
	#var anel_anterior: Array[NoMapa] = [inicio]
	
	var inicio := _novo_no(nos, NoMapa.Tipo.INICIO, Vector2.ZERO)
	var anel_anterior: Array[NoMapa] = [inicio]

	if TESTAR_BOSS:
		var boss := _novo_no(nos, NoMapa.Tipo.BOSS, Vector2(ESPACO, 0))
		_ligar(inicio, boss)
		return nos

	# Uma mesma referência angular para todos os anéis.
	var ang_base := rng.randf() * TAU

	for r in range(1, ANEIS + 1):
		var eh_boss := (r == ANEIS)
		var qtd := 1 if eh_boss else rng.randi_range(4, 6)
		var anel: Array[NoMapa] = []

		for i in range(qtd):
			var ang := ang_base + TAU * i / qtd + rng.randf_range(-0.25, 0.25)
			var raio := r * ESPACO + rng.randf_range(-20, 20)

			var tipo := NoMapa.Tipo.BOSS if eh_boss else _sortear_tipo(rng, r)

			anel.append(_novo_no(nos, tipo, Vector2.from_angle(ang) * raio))

		# Conecta os anéis preservando a ordem angular.
		if eh_boss:
			# Todas as conexões terminam no mesmo nó.
			var candidatos: Array = anel_anterior.duplicate()
			candidatos.sort_custom(func(a: NoMapa, b: NoMapa) -> bool:
				return a.posicao.distance_to(anel[0].posicao) < b.posicao.distance_to(anel[0].posicao)
			)

			for j in mini(3, candidatos.size()):
				_ligar(anel[0], candidatos[j] as NoMapa)
		else:
			# Cada nó recebe uma conexão ordenada com o anel anterior.
			for i in range(qtd):
				var indice_anterior := int(floor(float(i) * anel_anterior.size() / qtd))
				_ligar(anel[i], anel_anterior[indice_anterior])

		anel_anterior = anel

	# Garante pelo menos uma loja no mapa.
	var tem_loja := false

	for no in nos:
		if no.tipo == NoMapa.Tipo.LOJA:
			tem_loja = true
			break

	if not tem_loja:
		var candidatos_loja: Array[NoMapa] = []

		for no in nos:
			if no.tipo != NoMapa.Tipo.INICIO and no.tipo != NoMapa.Tipo.BOSS:
				candidatos_loja.append(no)

		if not candidatos_loja.is_empty():
			var escolhido := candidatos_loja[rng.randi_range(0, candidatos_loja.size() - 1)]
			escolhido.tipo = NoMapa.Tipo.LOJA
	
	# Garante pelo menos uma relíquia.
	var tem_reliquia := false

	for no in nos:
		if no.tipo == NoMapa.Tipo.RELIQUIA:
			tem_reliquia = true
			break

	if not tem_reliquia:
		var candidatos: Array[NoMapa] = []

		for no in nos:
			if no.tipo != NoMapa.Tipo.INICIO \
			and no.tipo != NoMapa.Tipo.BOSS \
			and no.tipo != NoMapa.Tipo.LOJA:
				candidatos.append(no)

		if not candidatos.is_empty():
			var escolhido := candidatos[rng.randi_range(0, candidatos.size() - 1)]
			escolhido.tipo = NoMapa.Tipo.RELIQUIA

	return nos


static func _novo_no(nos: Array[NoMapa], tipo: NoMapa.Tipo, pos: Vector2) -> NoMapa:
	var n := NoMapa.new()
	n.id = nos.size()
	n.tipo = tipo
	n.posicao = pos
	nos.append(n)
	return n


static func _ligar(a: NoMapa, b: NoMapa) -> void:
	if not a.vizinhos.has(b.id):
		a.vizinhos.append(b.id)

	if not b.vizinhos.has(a.id):
		b.vizinhos.append(a.id)


static func _sortear_tipo(rng: RandomNumberGenerator, anel: int) -> NoMapa.Tipo:
	var pesos := {
		NoMapa.Tipo.FACIL: maxi(5 - anel, 1),
		NoMapa.Tipo.MEDIO: 3,
		NoMapa.Tipo.DIFICIL: anel,
		NoMapa.Tipo.LOJA: 1,
		NoMapa.Tipo.RELIQUIA: 2,
	}

	var total := 0

	for p in pesos.values():
		total += p

	var x := rng.randi_range(1, total)

	for t in pesos:
		x -= pesos[t]

		if x <= 0:
			return t

	return NoMapa.Tipo.FACIL
