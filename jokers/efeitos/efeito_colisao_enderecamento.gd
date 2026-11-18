#class_name EfeitoColisaoEnderecamento
#extends JokerEfeito
#
## ctx["valores"]: Array[int] com os valores das cartas jogadas
#func modificar_dano_bruto(dano: float, ctx: Dictionary) -> float:
	#if ctx.get("estrutura") != &"hash":
		#return dano
	#var valores: Array = ctx.get("valores", [])
	#var colisoes := 0
	#for i in valores.size():
		#for k in range(i + 1, valores.size()):
			#if absi(valores[i] - valores[k]) <= 1:   # repetida ou vizinha
				#colisoes += 1
	#return dano * pow(1.3, colisoes)

class_name EfeitoColisaoEnderecamento
extends JokerEfeito

func modificar_modulo(m: int) -> int:
	return maxi(2, int(m / 3.0))   # nunca menos que 2
