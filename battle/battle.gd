extends Control

@export var cena_carta: PackedScene      # arraste card.tscn no inspetor
@export var cena_inimigo: PackedScene    # arraste enemy.tscn

@onready var _cartas: HBoxContainer = $Layout/DeckCard
@onready var _inimigos: HBoxContainer = $Layout/AreaInimigos

func _ready() -> void:	
	var baralho := _criar_baralho()
	baralho.shuffle()
	
	for d in baralho.slice(0, 8):
		var c = cena_carta.instantiate()
		_cartas.add_child(c)
		c.configurar(d)
		
	for i in 3:
		_inimigos.add_child(cena_inimigo.instantiate())


func _criar_baralho() -> Array[CardData]:
	var b: Array[CardData] = []
	
	for naipe in CardData.Naipe.values():
		for valor in range(1, 14):
			var d := CardData.new()
			d.valor = valor
			d.naipe = naipe
			b.append(d)
	return b
