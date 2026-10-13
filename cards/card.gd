extends Control

@onready var _valor: Label = $Painel/Margem/Caixa/Valor
@onready var _naipe: Label = $Painel/Margem/Caixa/Naipe

const SIMBOLOS := {
	CardData.Naipe.VENTO: "🌸",
	CardData.Naipe.RAIO: "◆",
	CardData.Naipe.FOGO: "♥",
	CardData.Naipe.GELO: "♠",
}

func configurar(d: CardData) -> void:
	_valor.text = str(d.valor)
	_naipe.text = SIMBOLOS[d.naipe]
