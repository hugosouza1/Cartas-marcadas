class_name SecaoLoja
extends VBoxContainer
## Base de toda seção da loja.
## Cada seção monta a própria UI por código, pede as compras ao Run
## e avisa a Loja com o sinal "mudou" para redesenhar tudo.

signal mudou
const FONTE_TITULO: Font = preload("res://assets/fonts/CinzelDecorative-Black.ttf")

# Sobrescreva nas seções: redesenha botões, preços e estados desabilitados.
func atualizar() -> void:
	pass


# ---------- helpers de UI ----------

func _titulo(texto: String) -> Label:
	var lbl := Label.new()
	lbl.text = texto.to_upper()
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_override("font", FONTE_TITULO)
	lbl.add_theme_font_size_override("font_size", 20)
	lbl.add_theme_color_override("font_color", Color("e2e8f0"))

	lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.65))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	add_child(lbl)
	return lbl


func _fileira() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	add_child(h)
	return h


# remove_child antes do queue_free: o layout já não conta o botão velho.
func _limpar(c: Node) -> void:
	for f in c.get_children():
		c.remove_child(f)
		f.queue_free()


func _botao(texto: String, dica: String, desabilitado: bool) -> Button:
	var b := Button.new()
	b.text = texto
	b.tooltip_text = dica
	b.disabled = desabilitado
	b.custom_minimum_size = Vector2(110, 60)
	return b


# Usa "nome"/"descricao" do JokerData se existirem; senão cai no id.
func _nome(j: JokerData) -> String:
	var n = j.get("nome")
	return str(n) if n != null else str(j.id)


func _descricao(j: JokerData) -> String:
	var d = j.get("descricao")
	return str(d) if d != null else ""
