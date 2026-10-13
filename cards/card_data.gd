class_name CardData
extends Resource

enum Naipe { VENTO, RAIO, FOGO, GELO }

@export var valor: int = 1        # 1 a 13
@export var naipe: Naipe = Naipe.FOGO
