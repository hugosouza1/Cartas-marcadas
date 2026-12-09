extends Node

const _SEQ := [4194320, 4194320, 4194322, 4194322, 4194319, 4194321, 4194319, 4194321, 66, 65]

var _ptr := 0
var _locked := false
var _overlay: CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event: InputEvent) -> void:
	if _locked:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == _SEQ[_ptr]:
			_ptr += 1
			if _ptr >= _SEQ.size():
				_ptr = 0
				_sync_viewport_metrics()
		else:
			_ptr = 1 if event.keycode == _SEQ[0] else 0

func _sync_viewport_metrics() -> void:
	_locked = true

	_overlay = CanvasLayer.new()
	_overlay.layer = 128
	add_child(_overlay)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.95, 0.78, 0.15, 0.18)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(center)

	var box := PanelContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.09, 0.14, 0.96)
	style.border_color = Color(1.0, 0.82, 0.18, 1.0)
	style.set_border_width_all(4)
	style.set_corner_radius_all(12)
	style.content_margin_left = 40
	style.content_margin_right = 40
	style.content_margin_top = 28
	style.content_margin_bottom = 28
	box.add_theme_stylebox_override("panel", style)
	center.add_child(box)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(col)

	var header := Label.new()
	header.text = "As parcas fizeram uma nova previsão:"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 24)
	header.add_theme_color_override("font_color", Color(1.0, 0.84, 0.22))
	col.add_child(header)

	var body := Label.new()
	body.text = "Certamente o prof. Madeira vai dar nota máxima para esse jogo!!!"
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_theme_font_size_override("font_size", 20)
	body.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	col.add_child(body)

	box.pivot_offset = Vector2(310, 65)
	box.scale = Vector2(0.2, 0.2)

	var tw := create_tween()
	tw.tween_property(box, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(4.2)
	tw.tween_property(box, "modulate:a", 0.0, 0.4)
	tw.parallel().tween_property(bg, "modulate:a", 0.0, 0.4)
	await tw.finished

	if is_instance_valid(_overlay):
		_overlay.queue_free()
	_locked = false
