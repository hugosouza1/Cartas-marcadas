class_name HashCalc
extends RefCounted

static func calcular(cartas: Array[CardData]) -> Dictionary:
	var contagem_valores := {}
	
	# 1. Conta a frequência de cada valor jogado
	for c in cartas:
		if not contagem_valores.has(c.valor):
			contagem_valores[c.valor] = []
		contagem_valores[c.valor].append(c)
		
	var maior_grupo_tamanho := 0
	var valor_principal := 0
	var cartas_validas: Array[CardData] = []
	
	# 2. Identifica o maior grupo de valores iguais (Hash)
	for valor in contagem_valores.keys():
		var grupo: Array = contagem_valores[valor]
		if grupo.size() > maior_grupo_tamanho:
			maior_grupo_tamanho = grupo.size()
			valor_principal = valor
			
	# Se encontrou repetição (ex: tamanho >= 2), filtra apenas as cartas do grupo principal
	if maior_grupo_tamanho >= 2:
		for c in contagem_valores[valor_principal]:
			cartas_validas.append(c)
			
	return {
		"tamanho_hash": maior_grupo_tamanho,
		"valor": valor_principal,
		"cartas_validas": cartas_validas
	}
