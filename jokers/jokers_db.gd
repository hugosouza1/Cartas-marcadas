extends Node

const PASTA := "res://jokers/dados/"

var _todos: Dictionary = {}

func _ready() -> void:
	for arq in DirAccess.get_files_at(PASTA):
		var nome := arq.trim_suffix(".remap")   # necessário no jogo exportado
		if not nome.ends_with(".tres"):
			continue
		var j := load(PASTA + nome) as JokerData
		if j == null:
			push_warning("Não carregou como JokerData: " + nome)
			continue
		_todos[j.id] = j

func get_joker(id: StringName) -> JokerData:
	return _todos.get(id)

func todos() -> Array:
	return _todos.values()
