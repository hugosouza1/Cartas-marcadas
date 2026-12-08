class_name SecaoJokers
extends SecaoLoja
## Ofertas de Jokers + reroll. Rerolls grátis vêm de Run.rerolls_gratis().

const QTD_OFERTAS := 3
const TAM_JOKER := Vector2(140, 196) # proporção 5:7

const CENA_JOKER_PADRAO: PackedScene = preload("res://jokers/joker.tscn")
@export var cena_joker: PackedScene = CENA_JOKER_PADRAO

var _ofertas: Array = []   # [{joker, comprado}]
var _rerolls_usados := 0
var _fileira_ofertas: HBoxContainer
var _btn_reroll: Button


func _ready() -> void:
	_garantir_estrutura()
	_titulo("Jokers")
	_fileira_ofertas = _fileira()
	_btn_reroll = Button.new()
	_btn_reroll.pressed.connect(_reroll)
	add_child(_btn_reroll)
	_sortear()


func _sortear() -> void:
	_ofertas.clear()
	for j in Run.sortear_jokers(QTD_OFERTAS):
		_ofertas.append({"joker": j, "comprado": false})


func atualizar() -> void:
	_limpar(_fileira_ofertas)
	var cheio := Run.slots.size() >= Run.MAX_SLOTS

	for o in _ofertas:
		var j: JokerData = o.joker
		var card := VBoxContainer.new()
		card.alignment = BoxContainer.ALIGNMENT_CENTER

		# 1. Sprite do Joker (via cena_joker)
		var slot := Control.new()
		slot.custom_minimum_size = TAM_JOKER
		slot.mouse_filter = Control.MOUSE_FILTER_PASS

		if cena_joker != null:
			var instancia := cena_joker.instantiate()
			slot.add_child(instancia)

			if instancia.has_method("apply_joker_data"):
				instancia.apply_joker_data(j)

			if instancia is Node2D:
				var joker_2d := instancia as Node2D
				joker_2d.position = TAM_JOKER * 0.5

				var tex_size := Vector2(450, 630)
				if joker_2d.has_node("Sprite2D"):
					var spr: Sprite2D = joker_2d.get_node("Sprite2D")
					if spr.texture != null:
						tex_size = spr.texture.get_size()

				var escala: float = minf(TAM_JOKER.x / tex_size.x, TAM_JOKER.y / tex_size.y)
				joker_2d.scale = Vector2(escala, escala)

		card.add_child(slot)

		# 2. Botão de compra abaixo da carta
		var b: Button
		if o.comprado:
			b = _botao("Comprado", "", true)
		else:
			var preco := Run.preco_final(j.preco)
			var dica := _descricao(j)
			if cheio:
				dica = "Slots cheios: venda um Joker na aba Vender.\n" + dica
			b = _botao("Comprar (%d$)" % preco, dica, cheio or Run.dinheiro < preco)
			b.pressed.connect(_comprar.bind(o))

		card.add_child(b)
		_fileira_ofertas.add_child(card)

	var custo := _custo_reroll()
	_btn_reroll.text = "Reroll (grátis)" if custo == 0 else "Reroll (%d$)" % custo
	_btn_reroll.disabled = Run.dinheiro < custo
	
func _garantir_estrutura() -> void:
	if cena_joker == null:
		cena_joker = CENA_JOKER_PADRAO
	if _fileira_ofertas == null:
		_fileira_ofertas = _fileira()


func _custo_reroll() -> int:
	return 0 if _rerolls_usados < Run.rerolls_gratis() else Run.PRECO_REROLL


func _comprar(o: Dictionary) -> void:
	if o.comprado:
		return
	if Run.comprar_joker(o.joker):
		o.comprado = true
		mudou.emit()


func _reroll() -> void:
	if not Run.pagar(_custo_reroll()):
		return
	_rerolls_usados += 1
	_sortear()
	mudou.emit()
