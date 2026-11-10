class_name EfeitoPonteiroSaltoCritico
extends JokerEfeito

# ctx["valores"]: Array[int] com os valores das cartas jogadas
func modificar_dano_bruto(dano: float, ctx: Dictionary) -> float:
	if ctx.get("estrutura") != &"lista":
		return dano
	var v: Array = ctx.get("valores", []).duplicate()
	if v.size() < 3:
		return dano
	v.sort()
	var lacunas := []
	for i in range(1, v.size()):
		lacunas.append(v[i] - v[i - 1])
	var contagem := {}
	for l in lacunas:
		contagem[l] = contagem.get(l, 0) + 1
	var iguais: int = contagem.values().max()   # quantas lacunas repetem a mesma distância
	var mult := 1.0 + 0.25 * (iguais - 1)
	if iguais == lacunas.size():
		mult *= 1.5                              # simetria perfeita
	return dano * mult
