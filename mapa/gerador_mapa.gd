class_name GeradorMapa

const ANEIS := 4
const ESPACO := 160.0

static func gerar(seed: int) -> Array[NoMapa]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var nos: Array[NoMapa] = []

	var inicio := _novo_no(nos, NoMapa.Tipo.INICIO, Vector2.ZERO)
	var anel_anterior: Array[NoMapa] = [inicio]

	for r in range(1, ANEIS + 1):
		var eh_boss := (r == ANEIS)
		var qtd := 1 if eh_boss else rng.randi_range(3, 5)
		var anel: Array[NoMapa] = []
		var ang_base := rng.randf() * TAU

		for i in qtd:
			var ang := ang_base + TAU * i / qtd + rng.randf_range(-0.25, 0.25)
			var raio := r * ESPACO + rng.randf_range(-20, 20)
			var tipo := NoMapa.Tipo.BOSS if eh_boss else _sortear_tipo(rng, r)
			anel.append(_novo_no(nos, tipo, Vector2.from_angle(ang) * raio))

		# conecta ao anel anterior: os 1-2 mais próximos
		for no in anel:
			var candidatos: Array = anel_anterior.duplicate()
			candidatos.sort_custom(func(a: NoMapa, b: NoMapa) -> bool:
				return a.posicao.distance_to(no.posicao) < b.posicao.distance_to(no.posicao))
			
			var n_con := 3 if eh_boss else rng.randi_range(1, 2)
			for j in mini(n_con, candidatos.size()):
				_ligar(no, candidatos[j] as NoMapa)

		anel_anterior = anel
	return nos

static func _novo_no(nos: Array[NoMapa], tipo: NoMapa.Tipo, pos: Vector2) -> NoMapa:
	var n := NoMapa.new()
	n.id = nos.size()
	n.tipo = tipo
	n.posicao = pos
	nos.append(n)
	return n

static func _ligar(a: NoMapa, b: NoMapa) -> void:
	if not a.vizinhos.has(b.id): a.vizinhos.append(b.id)
	if not b.vizinhos.has(a.id): b.vizinhos.append(a.id)

static func _sortear_tipo(rng: RandomNumberGenerator, anel: int) -> NoMapa.Tipo:
	var pesos := {
		NoMapa.Tipo.FACIL:   maxi(5 - anel, 1),
		NoMapa.Tipo.MEDIO:   3,
		NoMapa.Tipo.DIFICIL: anel,
		NoMapa.Tipo.LOJA:    1,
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
