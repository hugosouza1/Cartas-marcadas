class_name EnemyContainer
extends HBoxContainer

signal alvo_selecionado(zona: EnemySlot)

const CENA_ZONA: PackedScene = preload("res://battle/enemyContainer/enemy_slot.tscn")
const MAX_INIMIGOS := 5

var selecionando := false
var _zonas: Array[EnemySlot] = []

func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	for indice in MAX_INIMIGOS:
		var zona := CENA_ZONA.instantiate() as EnemySlot
		_zonas.append(zona)
		add_child(zona)
		zona.clicado.connect(_ao_clicar_zona)

func adicionar_inimigo(inimigo: Entity) -> bool:
	for zona in _zonas:
		if not zona.esta_ocupado():
			return zona.adicionar_inimigo(inimigo)
	return false

func obter_inimigos() -> Array[Entity]:
	var inimigos: Array[Entity] = []
	for zona in _zonas:
		var inimigo := zona.obter_inimigo()
		if inimigo != null:
			inimigos.append(inimigo)
	return inimigos

func obter_zonas() -> Array[EnemySlot]:
	return _zonas.duplicate()

func _ao_clicar_zona(zona: EnemySlot) -> void:
	print("Container recebeu clique!")
	print("Selecionando: ", selecionando)
	print("Zona ocupada: ", zona.esta_ocupado())

	if selecionando and zona.esta_ocupado():
		print("Emitindo alvo_selecionado!")
		alvo_selecionado.emit(zona)

func obter_alvo() -> EnemySlot:
	if selecionando:
		return null

	selecionando = true
	for zona in _zonas:
		zona.definir_selecionavel(true)

	var zona: EnemySlot = await alvo_selecionado

	selecionando = false
	for z in _zonas:
		z.definir_selecionavel(false)

	return zona

func obter_alvo_aleatorio() -> EnemySlot:
	var zonas_ocupadas: Array[EnemySlot] = []
	for zona in _zonas:
		if zona.esta_ocupado():
			zonas_ocupadas.append(zona)

	if zonas_ocupadas.is_empty():
		return null

	return zonas_ocupadas.pick_random()
