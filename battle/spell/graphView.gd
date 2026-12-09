class_name GraphView
extends Control

var nos: Array[int] = []
var arestas: Array[Vector2i] = []
var posicoes: Array[Vector2] = []

var gerador := GraphGenerator.new()

const CORES := {
	CardData.Naipe.VENTO: Color(0.14, 0.68, 0.36),
	CardData.Naipe.RAIO:  Color(0.92, 0.65, 0.10),
	CardData.Naipe.GELO:  Color(0.20, 0.58, 0.95),
	CardData.Naipe.FOGO:  Color(0.92, 0.22, 0.22),
}

const COR_PADRAO := Color(0.60, 0.65, 0.75)
const COR_FUNDO := Color(0.05, 0.07, 0.12, 0.92)
const COR_EIXO := Color(0.35, 0.42, 0.56, 0.22)
const COR_BORDA := Color(0.75, 0.62, 0.35, 0.45)

const MARGEM_INTERNA := 16.0
const RAIO_NO := 10.0


func atualizar(fogo: int, gelo: int, vento: int, raio: int) -> void:
	var resultado := gerador.gerar(fogo, gelo, vento, raio)

	nos.assign(resultado.get("nos", []))
	arestas.assign(resultado.get("arestas", []))
	posicoes.assign(resultado.get("posicoes", []))

	queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return

	var area := Rect2(Vector2.ZERO, size)
	draw_rect(area, COR_FUNDO, true)
	draw_rect(area, COR_BORDA, false, 1.5)

	# Linhas divisórias suaves dos 4 quadrantes (Fogo, Gelo, Vento, Raio)
	var centro := size * 0.5
	draw_line(Vector2(centro.x, 4.0), Vector2(centro.x, size.y - 4.0), COR_EIXO, 1.0)
	draw_line(Vector2(4.0, centro.y), Vector2(size.x - 4.0, centro.y), COR_EIXO, 1.0)

	var util_size := Vector2(
		maxf(size.x - MARGEM_INTERNA * 2.0, 1.0),
		maxf(size.y - MARGEM_INTERNA * 2.0, 1.0)
	)
	var origem := Vector2(MARGEM_INTERNA, MARGEM_INTERNA)

	var posicoes_reais: Array[Vector2] = []
	for posicao in posicoes:
		posicoes_reais.append(origem + posicao * util_size)

	# Desenhar conexões.
	for aresta in arestas:
		if aresta.x < 0 or aresta.x >= posicoes_reais.size() or aresta.y < 0 or aresta.y >= posicoes_reais.size():
			continue

		var p_a := posicoes_reais[aresta.x]
		var p_b := posicoes_reais[aresta.y]
		var mesmo_grupo := aresta.x < nos.size() and aresta.y < nos.size() and nos[aresta.x] == nos[aresta.y]

		var cor_linha := Color(0.55, 0.62, 0.74, 0.55) if mesmo_grupo else Color(0.95, 0.80, 0.42, 0.80)
		var largura := 2.0 if mesmo_grupo else 2.5
		draw_line(p_a, p_b, cor_linha, largura)

	# Desenhar vértices.
	for i in range(nos.size()):
		if i >= posicoes_reais.size():
			break
		var tipo_no: int = nos[i]
		var cor: Color = CORES.get(tipo_no, COR_PADRAO)

		# Halo discreto para destacar cada nó sobre o fundo escuro
		draw_circle(posicoes_reais[i], RAIO_NO + 2.5, cor * Color(1.0, 1.0, 1.0, 0.22))
		draw_circle(posicoes_reais[i], RAIO_NO, cor)
		draw_arc(posicoes_reais[i], RAIO_NO, 0.0, TAU, 24, Color(0.08, 0.10, 0.14, 0.90), 1.5)
