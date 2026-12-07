class_name AbaVender
extends SecaoLoja
## Aba "Vender": lista os Jokers equipados (Run.slots) com o valor de venda.

var _lbl_titulo: Label
var _fileira_slots: HBoxContainer
var _vazio: Label


func _ready() -> void:
	_lbl_titulo = _titulo("Seus Jokers")
	_fileira_slots = _fileira()
	_vazio = Label.new()
	_vazio.text = "Nenhum Joker equipado."
	add_child(_vazio)


func atualizar() -> void:
	_lbl_titulo.text = "Seus Jokers (%d/%d)" % [Run.slots.size(), Run.MAX_SLOTS]
	_limpar(_fileira_slots)
	_vazio.visible = Run.slots.is_empty()

	for j in Run.slots:
		var b := _botao(
			"%s\nvender: %d$" % [_nome(j), Run.valor_venda(j)],
			_descricao(j),
			false)
		b.pressed.connect(_vender.bind(j))
		_fileira_slots.add_child(b)


func _vender(j: JokerData) -> void:
	Run.vender(j)
	mudou.emit()
