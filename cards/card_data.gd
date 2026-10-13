class_name CardData
extends Resource

enum Naipe { VENTO, RAIO, FOGO, GELO }

@export var valor: int = 1        # 1 a 13
@export var naipe: Naipe = Naipe.FOGO

const L := 0.0
const C := 0.5
const R := 1.0

const LAYOUT_PIPS := {
	1:  [Vector2(C, 0.5)],
	2:  [Vector2(C, 0), Vector2(C, 1)],
	3:  [Vector2(C, 0), Vector2(C, 0.5), Vector2(C, 1)],
	4:  [Vector2(L, 0), Vector2(R, 0), Vector2(L, 1), Vector2(R, 1)],
	5:  [Vector2(L, 0), Vector2(R, 0), Vector2(C, 0.5), Vector2(L, 1), Vector2(R, 1)],
	6:  [Vector2(L, 0), Vector2(R, 0), Vector2(L, 0.5), Vector2(R, 0.5), Vector2(L, 1), Vector2(R, 1)],
	7:  [Vector2(L, 0), Vector2(R, 0), Vector2(C, 0.25), Vector2(L, 0.5), Vector2(R, 0.5), Vector2(L, 1), Vector2(R, 1)],
	8:  [Vector2(L, 0), Vector2(R, 0), Vector2(C, 0.25), Vector2(L, 0.5), Vector2(R, 0.5), Vector2(C, 0.75), Vector2(L, 1), Vector2(R, 1)],
	9:  [Vector2(L, 0), Vector2(R, 0), Vector2(L, 0.33), Vector2(R, 0.33), Vector2(C, 0.5), Vector2(L, 0.67), Vector2(R, 0.67), Vector2(L, 1), Vector2(R, 1)],
	10: [Vector2(L, 0), Vector2(R, 0), Vector2(C, 0.17), Vector2(L, 0.33), Vector2(R, 0.33), Vector2(L, 0.67), Vector2(R, 0.67), Vector2(C, 0.83), Vector2(L, 1), Vector2(R, 1)],
}
