 
class_name JokerData
extends Resource

@export var id: StringName
@export var nome: String
@export_multiline var desc: String
@export var preco: int
@export var arte: Texture2D          # a carta personalizada de cada um
@export var consumivel := false      # BSOD
@export var efeito: JokerEfeito     
