@tool
extends EditorScript

# Rodar: abrir este arquivo no editor de script e File > Run (Ctrl+Shift+X)

const PASTA := "res://jokers/dados/"
const PASTA_EFEITOS := "res://jokers/efeitos/"
const SOBRESCREVER := true   # true = recria mesmo os que já existem (apaga a arte)

const JOKERS := [
	{"id": "overclock_nucleo", "nome": "Overclock de Núcleo", "preco": 40, "consumivel": false,
	 "desc": "Mão pura de fogo: dano explosivo e queimadura residual por turno."},
	{"id": "zero_absoluto", "nome": "Zero Absoluto", "preco": 40, "consumivel": false,
	 "desc": "Mão pura de gelo: congela o deus por 1 turno completo."},
	{"id": "sobrecarga_tensao", "nome": "Sobrecarga de Tensão", "preco": 40, "consumivel": false,
	 "desc": "Mão pura de raio: atrasa o próximo ataque do deus em 1 rodada."},
	{"id": "ciclone", "nome": "Ciclone", "preco": 40, "consumivel": false,
	 "desc": "Mão pura de vento: corta o poder do próximo ataque do deus pela metade."},
	{"id": "colisao_enderecamento", "nome": "Colisão de Endereçamento", "preco": 50, "consumivel": false,
	 "desc": "Tabela Hash: multiplica o dano bruto conforme as repetições e a proximidade das cartas jogadas."},
	{"id": "ponteiro_salto_critico", "nome": "Ponteiro de Salto Crítico", "preco": 50, "consumivel": false,
	 "desc": "Lista Encadeada: aumenta o dano bruto conforme a simetria das lacunas entre as cartas da mão."},
	{"id": "algoritmo_otimizado", "nome": "Algoritmo Otimizado (O(1))", "preco": 40, "consumivel": false,
	 "desc": "Quanto menos mãos você gastar na fase, mais moedas ganha."},
	{"id": "open_source", "nome": "Licença Open Source", "preco": 30, "consumivel": false,
	 "desc": "25% de desconto na loja e 1 reroll grátis por loja."},
	{"id": "garbage_collector", "nome": "Garbage Collector", "preco": 35, "consumivel": false,
	 "desc": "Converte as cartas descartadas em dano residual direto na vida do deus."},
	{"id": "memory_leak", "nome": "Memory Leak", "preco": 45, "consumivel": false,
	 "desc": "Acumula multiplicador de dano a cada carta guardada na mão sem usar."},
	{"id": "deadlock", "nome": "Deadlock", "preco": 50, "consumivel": false,
	 "desc": "Cancela o primeiro ataque do deus. Você ganha dois turnos seguidos, ambos com metade do dano."},
	{"id": "bsod", "nome": "Tela Azul da Morte (BSOD)", "preco": 25, "consumivel": true,
	 "desc": "Uso único: executa o deus na hora se a vida dele cair abaixo de 10% (3% se for chefe)."},
]

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(PASTA)
	var criados := 0
	for d in JOKERS:
		var caminho: String = PASTA + d.id + ".tres"
		if FileAccess.file_exists(caminho) and not SOBRESCREVER:
			print("Pulado (já existe): ", caminho)
			continue


		var saa = load("res://jokers/joker_data.gd")
		print("tipo carregado: ", saa)
		print("compila: ", saa.can_instantiate())
		print("base: ", saa.get_instance_base_type())
		print("começo do arquivo:\n", saa.source_code.left(200))
		
		var j = load("res://jokers/joker_data.gd").new()
		print(j.get_class(), " | ", j.get_script().resource_path)					
		j.id = StringName(d.id)
		j.nome = d.nome
		j.desc = d.desc
		j.preco = d.preco
		j.consumivel = d.consumivel

		# usa o script de efeito se já existir, senão um efeito neutro
		# usa o script de efeito se já existir, senão um efeito neutro
		var script_efeito = PASTA_EFEITOS + "efeito_" + d.id + ".gd"
		j.efeito = JokerEfeito.new()
		if ResourceLoader.exists(script_efeito):
			var s = load(script_efeito)
			if s is GDScript and s.can_instantiate():
				j.efeito = s.new()
			else:
				push_warning("Efeito com erro, usando neutro: " + script_efeito)
		else:
			j.efeito = JokerEfeito.new()

		var erro := ResourceSaver.save(j, caminho)
		if erro == OK:
			criados += 1
			print("Criado: ", caminho)
		else:
			push_error("Falha ao salvar %s (erro %d)" % [caminho, erro])

	EditorInterface.get_resource_filesystem().scan()
	print("Pronto: %d Joker(s) criado(s)." % criados)
