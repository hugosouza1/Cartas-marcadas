extends Control

signal morreu(inimigo: Control)

@onready var _nome: Label = %Nome
@onready var _imagem: TextureRect = $VBoxContainer/Imagem
@onready var _barra: ProgressBar = %Vida

var _vida: int
var _vida_max: int
var ataque := 60   # dano que ele causa por turno (só faz sentido nos inimigos)

func configurar(nome: String, vida: int, textura: Texture2D = null) -> void:
	_vida_max = vida
	_vida = vida
	_nome.text = nome
	_barra.max_value = vida
	_barra.value = vida
	if textura:
		_imagem.texture = textura

func receber_dano(valor: int) -> void:
	_vida = max(_vida - valor, 0)
	_barra.value = _vida
	if _vida == 0:
		morreu.emit()
