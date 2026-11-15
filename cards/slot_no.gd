extends Control

signal soltou_sobre(origem: Control, destino: Control)

var dados: CardData
var _carta: Control

func configurar(d: CardData, cena_carta: PackedScene) -> void:
	dados = d
	custom_minimum_size = Vector2(100, 140)
	_carta = cena_carta.instantiate()
	add_child(_carta)
	_carta.set_anchors_preset(Control.PRESET_FULL_RECT)
	_carta.configurar(d)
	_ignorar_mouse(_carta)

func _ignorar_mouse(no: Node) -> void:
	if no is Control:
		no.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for filho in no.get_children():
		_ignorar_mouse(filho)

# --- drag and drop nativo ---

func _get_drag_data(_pos: Vector2) -> Variant:
	var previa := _carta.duplicate()
	previa.modulate.a = 0.85
	previa.position = -previa.custom_minimum_size / 2     # carta presa no centro do cursor
	var ancora := Control.new()
	ancora.add_child(previa)
	set_drag_preview(ancora)
	modulate.a = 0.3                                       # "buraco" onde a carta estava
	return {"slot": self}

func _can_drop_data(_pos: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("slot") and data["slot"] != self

func _drop_data(_pos: Vector2, data: Variant) -> void:
	soltou_sobre.emit(data["slot"], self)

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		modulate.a = 1.0
