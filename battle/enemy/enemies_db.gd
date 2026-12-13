extends Node

const PASTA := "res://battle/enemy/dados/"

var _todos: Dictionary = {}

func _ready() -> void:
	if not DirAccess.dir_exists_absolute(PASTA):
		return
	for arq in DirAccess.get_files_at(PASTA):
		var nome := arq.trim_suffix(".remap")
		if not nome.ends_with(".tres"):
			continue
		var e := load(PASTA + nome) as EnemyData
		if e == null:
			push_warning("Não carregou como EnemyData: " + nome)
			continue
		_todos[e.id] = e

func get_enemy(id: StringName) -> EnemyData:
	return _todos.get(id)

func por_ato(ato: Run.Ato) -> Array[EnemyData]:
	var lista: Array[EnemyData] = []
	for e: EnemyData in _todos.values():
		if e.pontos > 0 and int(e.ato) <= int(ato):
			lista.append(e)
	return lista

func todos() -> Array:
	return _todos.values()
