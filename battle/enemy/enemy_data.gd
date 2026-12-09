class_name EnemyData
extends Resource

@export var id: StringName
@export var nome: String
@export_multiline var desc: String
@export var vida_max: int = 30
@export var ataque: int = 2
@export var arte: Texture2D
@export var tipo_sala: NoMapa.Tipo = NoMapa.Tipo.FACIL
@export var ato: Run.Ato = Run.Ato.ATO_1
@export var pontos: int = 1
@export var comportamento: EnemyComportamento
