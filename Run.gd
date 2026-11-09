extends Node

const CENA_INICIO := "res://inicio/inicio.tscn"
const CENA_MAPA   := "res://mapa/mapa.tscn"
const CENA_BATALHA := "res://battle/battle.tscn"
const CENA_LOJA   := "res://loja/loja.tscn"

# parâmetros por tipo de fase (ajuste depois)
const PARAMS := {
	NoMapa.Tipo.INICIO:  {"vida_inimigo": 20, "inimigos": 1, "recompensa": 5},
	NoMapa.Tipo.FACIL:   {"vida_inimigo": 30, "inimigos": 1, "recompensa": 10},
	NoMapa.Tipo.MEDIO:   {"vida_inimigo": 60, "inimigos": 2, "recompensa": 25},
	NoMapa.Tipo.DIFICIL: {"vida_inimigo": 100, "inimigos": 3, "recompensa": 50},
	NoMapa.Tipo.BOSS:    {"vida_inimigo": 300, "inimigos": 1, "recompensa": 0},
}

var mapa: Array[NoMapa] = []
var no_atual := 0
var dinheiro := 0
var params_batalha := {}
var tipo_batalha := NoMapa.Tipo.FACIL



var jokers: Array[String] = []   # ids dos itens comprados


func nova_run() -> void:
	mapa = GeradorMapa.gerar(randi())
	no_atual = 0
	dinheiro = 0
	jokers.clear()
	get_tree().change_scene_to_file(CENA_MAPA)

func entrar_no(no: NoMapa) -> void:
	no_atual = no.id
	match no.tipo:
		NoMapa.Tipo.LOJA:
			get_tree().change_scene_to_file(CENA_LOJA)
		_:
			tipo_batalha = no.tipo
			params_batalha = PARAMS[no.tipo] 
			get_tree().change_scene_to_file(CENA_BATALHA)  # ← aqui vai pra batalha

func fim_batalha(vitoria: bool) -> void:
	if not vitoria or tipo_batalha == NoMapa.Tipo.BOSS:
		get_tree().change_scene_to_file(CENA_INICIO)
		return
	mapa[no_atual].visitado = true
	dinheiro += params_batalha["recompensa"]
	get_tree().change_scene_to_file(CENA_MAPA)


func sair_da_loja() -> void:
	mapa[no_atual].visitado = true   # libera os vizinhos da loja
	get_tree().change_scene_to_file(CENA_MAPA)
