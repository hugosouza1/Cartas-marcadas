extends Node2D

@onready var sprite_2d: Sprite2D = get_node_or_null("Sprite2D")
@onready var collision_shape: CollisionShape2D = get_node_or_null("Area2D/CollisionShape2D")
@onready var tooltip_panel: PanelContainer = get_node_or_null("PanelContainer")
@onready var tooltip_label: Label = get_node_or_null("PanelContainer/TooltipLabel")

var joker_name: String = ""
var joker_description: String = ""

func _ready() -> void:
	_sync_nodes()
	if tooltip_panel != null:
		tooltip_panel.visible = false

func _sync_nodes() -> void:
	if sprite_2d == null:
		sprite_2d = get_node_or_null("Sprite2D")
	if collision_shape == null:
		collision_shape = get_node_or_null("Area2D/CollisionShape2D")
	if tooltip_panel == null:
		tooltip_panel = get_node_or_null("PanelContainer")
	if tooltip_label == null:
		tooltip_label = get_node_or_null("PanelContainer/TooltipLabel")

func apply_joker_data(data: JokerData) -> void:
	if data == null:
		return

	_sync_nodes()
	joker_name = data.nome
	joker_description = data.desc

	var texture: Texture2D = data.get_sprite_texture()
	if sprite_2d != null:
		sprite_2d.texture = texture

	if texture != null and collision_shape != null and collision_shape.shape is RectangleShape2D:
		var rect_shape: RectangleShape2D = collision_shape.shape as RectangleShape2D
		rect_shape.size = texture.get_size()

func _on_area_2d_mouse_entered() -> void:
	_sync_nodes()
	if tooltip_label != null:
		tooltip_label.text = "%s\n%s" % [joker_name, joker_description]
	if tooltip_panel != null:
		tooltip_panel.visible = true

func _on_area_2d_mouse_exited() -> void:
	_sync_nodes()
	if tooltip_panel != null:
		tooltip_panel.visible = false
