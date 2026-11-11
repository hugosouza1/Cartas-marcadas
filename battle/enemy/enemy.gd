extends Control

signal morreu(inimigo: Control)

@onready var _nome: Label = %Nome
@onready var _imagem: TextureRect = $VBoxContainer/Imagem
@onready var _barra: ProgressBar = %Vida
@onready var _lbl_vida: Label = %LabelVida

var _vida: int
var _vida_max: int
var ataque := 2   # dano que ele causa por turno (só faz sentido nos inimigos)

func configurar(nome: String, vida: int, textura: Texture2D = null) -> void:
	_vida_max = vida
	_vida = vida
	_nome.text = nome
	if textura:
		_imagem.texture = textura
	_atualizar_barra()

func receber_dano(valor: int) -> void:
	if _vida <= 0:
		return
	_vida = maxi(_vida - valor, 0)
	_atualizar_barra()
	if _vida == 0:
		morreu.emit()


func _atualizar_barra() -> void:
	_barra.max_value = _vida_max
	_barra.value = _vida
	_lbl_vida.text = "%d / %d" % [maxi(_vida, 0), _vida_max]
