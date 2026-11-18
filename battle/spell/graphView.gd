class_name GraphView
extends Control

var nos: Array[int] = []
var arestas: Array[Vector2i] = []
var posicoes: Array[Vector2] = []

var gerador := GraphGenerator.new()

const CORES := {
	CardData.Naipe.VENTO: Color(0.10, 0.58, 0.30),
	CardData.Naipe.RAIO:  Color(0.82, 0.55, 0.05),
	CardData.Naipe.GELO:  Color(0.12, 0.48, 0.85),
	CardData.Naipe.FOGO:  Color(0.85, 0.15, 0.15),
}

func atualizar(fogo: int, gelo: int, vento: int, raio: int) -> void:
	var resultado := gerador.gerar(fogo, gelo, vento, raio)

	nos = resultado["nos"]
	arestas = resultado["arestas"]
	posicoes = resultado["posicoes"]

	queue_redraw()


func _draw() -> void:
	var posicoes_reais: Array[Vector2] = []

	for posicao in posicoes:
		posicoes_reais.append(posicao * size)

	# Desenhar conexões.
	for aresta in arestas:
		draw_line(
			posicoes_reais[aresta.x],
			posicoes_reais[aresta.y],
			Color("#858585"),
			2.5
		)

	# Desenhar vértices.
	for i in range(nos.size()):
		draw_circle(
			posicoes_reais[i],
			12.0,
			CORES[nos[i]]
		)
