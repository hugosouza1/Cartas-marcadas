class_name AbaVender
extends SecaoLoja
## Aba "Vender": lista os Jokers equipados (Run.slots) com o valor de venda.

const CENA_JOKER_PADRAO: PackedScene = preload("res://jokers/joker.tscn")
const JokerUIHelper = preload("res://jokers/joker_ui.gd")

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

		var slot := JokerUIHelper.criar_slot(joker_data, cena_joker, JokerUIHelper.TAM_LOJA)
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
