class_name AbaVender
extends SecaoLoja
## Aba "Vender": lista os Jokers equipados (Run.slots) com o valor de venda.

const TAM_JOKER := Vector2(140, 196) # proporção 5:7
const CENA_JOKER_PADRAO: PackedScene = preload("res://jokers/joker.tscn") 

@export var cena_joker: PackedScene = CENA_JOKER_PADRAO

var _lbl_titulo: Label
var _fileira_slots: HBoxContainer
var _vazio: Label


func _ready() -> void:
	_lbl_titulo = _titulo("Seus Jokers")
	_fileira_slots = _fileira()
	_vazio = Label.new()
	_vazio.text = "Nenhum Joker equipado."
	add_child(_vazio)


func _garantir_estrutura() -> void:
	if cena_joker == null:
		cena_joker = CENA_JOKER_PADRAO
	if _fileira_slots == null:
		_fileira_slots = _fileira()
	if _lbl_titulo == null:
		_lbl_titulo = _titulo("Seus Jokers")
	if _vazio == null:
		_vazio = Label.new()
		_vazio.text = "Nenhum Joker equipado."
		add_child(_vazio)


func atualizar() -> void:
	_garantir_estrutura()
	_lbl_titulo.text = "Seus Jokers (%d/%d)" % [Run.slots.size(), Run.MAX_SLOTS]
	_limpar(_fileira_slots)
	_vazio.visible = Run.slots.is_empty()

	for j in Run.slots:
		if not (j is JokerData):
			continue

		var joker_data: JokerData = j as JokerData
		var card := VBoxContainer.new()
		card.alignment = BoxContainer.ALIGNMENT_CENTER

		var slot := Control.new()
		slot.custom_minimum_size = TAM_JOKER
		slot.mouse_filter = Control.MOUSE_FILTER_PASS

		if cena_joker != null:
			var instancia := cena_joker.instantiate()
			slot.add_child(instancia)

			if instancia.has_method("apply_joker_data"):
				instancia.apply_joker_data(joker_data)

			if instancia is Node2D:
				var joker_2d: Node2D = instancia as Node2D
				joker_2d.position = TAM_JOKER * 0.5

				var tex_size := Vector2(450, 630)
				if joker_2d.has_node("Sprite2D"):
					var spr: Sprite2D = joker_2d.get_node("Sprite2D")
					if spr.texture != null:
						tex_size = spr.texture.get_size()

				var escala: float = minf(TAM_JOKER.x / tex_size.x, TAM_JOKER.y / tex_size.y)
				joker_2d.scale = Vector2(escala, escala)
		else:
			var aviso := Label.new()
			aviso.text = "[sem cena_joker]\n%s" % joker_data.nome
			aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			aviso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			aviso.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			aviso.add_theme_color_override("font_color", Color.YELLOW)
			slot.add_child(aviso)

		card.add_child(slot)

		var b := _botao(
			"%s\nvender: %d$" % [_nome(joker_data), Run.valor_venda(joker_data)],
			_descricao(joker_data),
			false
		)
		b.pressed.connect(_vender.bind(joker_data))
		card.add_child(b)

		_fileira_slots.add_child(card)


func _vender(j: JokerData) -> void:
	Run.vender(j)
	mudou.emit()
