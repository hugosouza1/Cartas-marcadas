class_name EnemySlot
extends PanelContainer

signal clicado(zona: EnemySlot)

@onready var _conteudo: VBoxContainer = $Conteudo
@onready var _vazio: Label = $Conteudo/Vazio

var inimigo: Entity = null

var _estilo_normal: StyleBoxFlat
var _estilo_hover: StyleBoxFlat
var _estilo_alvo: StyleBoxFlat
var _selecionavel := false
var _tween_alvo: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_conteudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vazio.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_criar_estilos()

	mouse_entered.connect(_ao_mouse_entrar)
	mouse_exited.connect(_ao_mouse_sair)


func _criar_estilos() -> void:
	_estilo_normal = StyleBoxFlat.new()
	_estilo_normal.bg_color = Color(0.15, 0.15, 0.15, 0.12)
	_estilo_normal.set_border_width_all(1)
	_estilo_normal.border_color = Color(1.0, 1.0, 1.0, 0.2)
	_estilo_normal.set_corner_radius_all(8)

	_estilo_hover = StyleBoxFlat.new()
	_estilo_hover.bg_color = Color(0.8, 0.05, 0.05, 0.35)
	_estilo_hover.set_border_width_all(2)
	_estilo_hover.border_color = Color(1.0, 0.2, 0.2, 0.85)
	_estilo_hover.set_corner_radius_all(8)

	_estilo_alvo = StyleBoxFlat.new()
	_estilo_alvo.bg_color = Color(0.85, 0.65, 0.10, 0.22)
	_estilo_alvo.set_border_width_all(2)
	_estilo_alvo.border_color = Color(1.0, 0.85, 0.25, 0.95)
	_estilo_alvo.set_corner_radius_all(8)

	add_theme_stylebox_override("panel", _estilo_normal)
	_vazio.modulate.a = 0.25


func _ao_mouse_entrar() -> void:
	if esta_ocupado():
		add_theme_stylebox_override("panel", _estilo_hover)


func _ao_mouse_sair() -> void:
	add_theme_stylebox_override("panel", _estilo_alvo if _selecionavel else _estilo_normal)


func definir_selecionavel(ativo: bool) -> void:
	_selecionavel = ativo and esta_ocupado()
	if _tween_alvo and _tween_alvo.is_valid():
		_tween_alvo.kill()

	if _selecionavel:
		add_theme_stylebox_override("panel", _estilo_alvo)
		_tween_alvo = create_tween().set_loops()
		_tween_alvo.tween_property(self, "modulate:a", 0.72, 0.45).set_trans(Tween.TRANS_SINE)
		_tween_alvo.tween_property(self, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	else:
		modulate.a = 1.0
		add_theme_stylebox_override("panel", _estilo_normal)


func esta_ocupado() -> bool:
	return is_instance_valid(inimigo)


func adicionar_inimigo(novo_inimigo: Entity) -> bool:
	if esta_ocupado() or novo_inimigo == null:
		return false

	inimigo = novo_inimigo
	_vazio.hide()
	_conteudo.alignment = BoxContainer.ALIGNMENT_CENTER
	inimigo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	inimigo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_conteudo.add_child(inimigo)

	_configurar_filtro_mouse(inimigo)
	
	inimigo.morreu.connect(_ao_inimigo_morrer)
	inimigo.tree_exited.connect(_ao_inimigo_sair)

	return true


func _ao_inimigo_morrer(_e: Entity) -> void:
	inimigo = null


func obter_inimigo() -> Entity:
	if not esta_ocupado():
		return null

	return inimigo


func _configurar_filtro_mouse(no: Node) -> void:
	if no is Control:
		no.mouse_filter = Control.MOUSE_FILTER_IGNORE

	for filho in no.get_children():
		_configurar_filtro_mouse(filho)


func _ao_inimigo_sair() -> void:
	inimigo = null
	_vazio.show()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if esta_ocupado():
				print("Clique recebido pela zona: ", name)
				clicado.emit(self)
				accept_event()
