extends Control

signal morreu(inimigo: Control)

@onready var _barra: ProgressBar = %Vida
@onready var _nome: Label = %Nome

var vida_max := 100
var vida := 100

func configurar(nome: String, vida_maxima: int) -> void:
	_nome.text = nome
	vida_max = vida_maxima
	vida = vida_maxima
	_barra.max_value = vida_maxima
	_barra.value = vida

func receber_dano(valor: int) -> void:
	vida = max(vida - valor, 0)
	_barra.value = vida
	if vida == 0:
		morreu.emit(self)
		queue_free()
