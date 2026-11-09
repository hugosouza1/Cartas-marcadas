extends Node2D

func _ready():
	$HUD/LabelDinheiro.text = "$ %d" % Run.dinheiro
	for no in Run.mapa:
		var btn := Button.new()
		btn.text = _rotulo(no.tipo)
		btn.custom_minimum_size = Vector2(80, 80)
		btn.position = no.posicao - btn.custom_minimum_size / 2
		btn.disabled = not _acessivel(no)
		btn.pressed.connect(Run.entrar_no.bind(no))
		$Nos.add_child(btn)
	queue_redraw()

func _draw():
	for no in Run.mapa:
		for v in no.vizinhos:
			if v > no.id:
				draw_line(no.posicao, Run.mapa[v].posicao, Color.GRAY, 3.0)

func _acessivel(no: NoMapa) -> bool:
	if no.visitado:
		return false
	# começo da run: só o nó 0 está liberado
	if not Run.mapa[0].visitado:
		return no.id == 0
	# depois: qualquer nó ligado a algum nó já visitado
	for v in no.vizinhos:
		if Run.mapa[v].visitado:
			return true
	return false

func _rotulo(t: NoMapa.Tipo) -> String:
	return {
		NoMapa.Tipo.INICIO: "Início", NoMapa.Tipo.FACIL: "Fácil",
		NoMapa.Tipo.MEDIO: "Médio", NoMapa.Tipo.DIFICIL: "Difícil",
		NoMapa.Tipo.LOJA: "Loja", NoMapa.Tipo.BOSS: "BOSS",
	}[t]
