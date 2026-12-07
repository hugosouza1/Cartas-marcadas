class_name NoMapa
extends RefCounted

enum Tipo { INICIO, FACIL, MEDIO, DIFICIL, LOJA, BOSS, RELIQUIA, }

var id: int
var tipo: Tipo
var posicao: Vector2          # posição no mapa (já calculada)
var vizinhos: Array[int] = [] # ids dos nós conectados
var visitado := false
