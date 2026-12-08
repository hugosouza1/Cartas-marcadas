 
class_name JokerData
extends Resource

const SPRITE_FOLDER := "res://assets/sprites/cards/"

@export var id: StringName
@export var nome: String
@export_multiline var desc: String
@export var preco: int
@export var arte: Texture2D          # a carta personalizada de cada um
@export var consumivel := false      # BSOD
@export var efeito: JokerEfeito     

func get_sprite_texture() -> Texture2D:
	if arte != null:
		return arte

	var id_str := String(id).strip_edges()
	if id_str.is_empty():
		return null

	var file_name := id_str if id_str.ends_with(".png") else id_str + ".png"
	var path := SPRITE_FOLDER.path_join(file_name)

	if not ResourceLoader.exists(path):
		push_warning("Sprite não encontrado para o Joker '%s' em: %s" % [id_str, path])
		return null

	return load(path) as Texture2D
