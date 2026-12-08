extends Node2D

@onready var sprite_2d: Sprite2D = get_node_or_null("Sprite2D")
@onready var area_2d: Area2D = get_node_or_null("Area2D")
@onready var collision_shape: CollisionShape2D = get_node_or_null("Area2D/CollisionShape2D")
@onready var panel_container: PanelContainer = get_node_or_null("PanelContainer")
@onready var label: Label = get_node_or_null("PanelContainer/Label")

var joker_name: String = ""
var joker_description: String = ""

func _ready() -> void:
	_sync_nodes()
	if panel_container != null:
		panel_container.visible = false
		
	if area_2d != null:
		area_2d.input_pickable = true
		if not area_2d.mouse_entered.is_connected(_on_area_2d_mouse_entered):
			area_2d.mouse_entered.connect(_on_area_2d_mouse_entered)
		if not area_2d.mouse_exited.is_connected(_on_area_2d_mouse_exited):
			area_2d.mouse_exited.connect(_on_area_2d_mouse_exited)

	if panel_container != null:
		panel_container.visible = false
		# Evita que o próprio painel bloqueie ou dispare eventos estranhos de mouse
		panel_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if label != null:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _sync_nodes() -> void:
	if sprite_2d == null:
		sprite_2d = get_node_or_null("Sprite2D")
	if collision_shape == null:
		collision_shape = get_node_or_null("Area2D/CollisionShape2D")
	if panel_container == null:
		panel_container = get_node_or_null("PanelContainer")
	if label == null:
		label = get_node_or_null("PanelContainer/TooltipLabel")

func apply_joker_data(data: JokerData) -> void:
	if data == null:
		return

	_sync_nodes()
	joker_name = data.nome
	joker_description = data.desc

	var texture: Texture2D = data.get_sprite_texture()
	if sprite_2d != null:
		sprite_2d.texture = texture

	if texture != null and collision_shape != null:
		if collision_shape.shape == null:
			collision_shape.shape = RectangleShape2D.new()
		if collision_shape.shape is RectangleShape2D:
			var rect := collision_shape.shape as RectangleShape2D
			rect.size = texture.get_size()

func _on_area_2d_mouse_entered() -> void:
	_sync_nodes()
	if label != null:
		label.text = "%s\n%s" % [joker_name, joker_description]
	if panel_container != null:
		panel_container.z_index = 50
		panel_container.visible = true

func _on_area_2d_mouse_exited() -> void:
	_sync_nodes()
	if panel_container != null:
		panel_container.visible = false
