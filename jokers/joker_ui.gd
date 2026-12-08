class_name JokerUIHelper
extends RefCounted

# proporção 5:7
const TAM_PADRAO := Vector2(80, 112) 
const TAM_LOJA := Vector2(140, 196)
const TAM_ARTE_ORIG := Vector2(450, 630)


static func criar_slot(
	j: JokerData,
	cena_joker: PackedScene,
	tam: Vector2 = TAM_PADRAO,
	largura_tooltip: float = 260.0
) -> Control:
	var slot := Control.new()
	slot.custom_minimum_size = tam
	slot.mouse_filter = Control.MOUSE_FILTER_STOP

	if cena_joker == null or j == null:
		return slot

	var instancia := cena_joker.instantiate()
	slot.add_child(instancia)

	if instancia.has_method("apply_joker_data"):
		instancia.apply_joker_data(j)

	if instancia is Node2D:
		var joker_2d := instancia as Node2D
		joker_2d.position = tam * 0.5

		var tex_size := TAM_ARTE_ORIG
		if joker_2d.has_node("Sprite2D"):
			var spr := joker_2d.get_node("Sprite2D") as Sprite2D
			if spr != null and spr.texture != null:
				tex_size = spr.texture.get_size()

		var escala := minf(tam.x / tex_size.x, tam.y / tex_size.y)
		joker_2d.scale = Vector2(escala, escala)

	_configurar_hover(slot, instancia, j, largura_tooltip)
	return slot


static func _configurar_hover(
	slot: Control,
	instancia: Node,
	j: JokerData,
	largura_tooltip: float
) -> void:
	var painel := instancia.get_node_or_null("PanelContainer") as PanelContainer
	if painel == null:
		return

	var lbl := _encontrar_label(painel)
	painel.visible = false
	painel.top_level = true
	painel.z_index = 100
	painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	painel.custom_minimum_size = Vector2(largura_tooltip, 0.0)
	painel.size = Vector2(largura_tooltip, 0.0)
	painel.add_theme_stylebox_override("panel", _criar_estilo_tooltip())

	if lbl != null:
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.custom_minimum_size = Vector2(maxf(40.0, largura_tooltip - 20.0), 0.0)
		lbl.add_theme_font_size_override("font_size", 15)
		lbl.add_theme_color_override("font_color", Color(0.96, 0.96, 0.98, 1.0))

	slot.mouse_entered.connect(func() -> void:
		if not is_instance_valid(painel) or not is_instance_valid(slot):
			return
		if lbl != null:
			lbl.text = "%s\n%s" % [j.nome, j.desc]

		painel.visible = true
		painel.reset_size()
		await slot.get_tree().process_frame
		if not is_instance_valid(painel) or not is_instance_valid(slot):
			return

		var rect := slot.get_global_rect()
		var pos_x := rect.position.x + (rect.size.x - painel.size.x) * 0.5
		var pos_y := rect.position.y - painel.size.y - 8.0

		var viewport_size := slot.get_viewport_rect().size
		pos_x = clampf(pos_x, 8.0, maxf(8.0, viewport_size.x - painel.size.x - 8.0))
		if pos_y < 8.0:
			pos_y = rect.end.y + 8.0

		painel.position = Vector2(pos_x, pos_y)
	)

	slot.mouse_exited.connect(func() -> void:
		if is_instance_valid(painel):
			painel.visible = false
	)


static func _encontrar_label(painel: PanelContainer) -> Label:
	if painel.has_node("TooltipLabel"):
		return painel.get_node("TooltipLabel") as Label
	if painel.has_node("Label"):
		return painel.get_node("Label") as Label
	for child in painel.get_children():
		if child is Label:
			return child as Label
	return null


static func _criar_estilo_tooltip() -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.08, 0.10, 0.16, 0.96)
	estilo.border_color = Color(0.90, 0.72, 0.28, 0.95)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(8)
	estilo.set_content_margin_all(10)
	estilo.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	estilo.shadow_size = 6
	return estilo
