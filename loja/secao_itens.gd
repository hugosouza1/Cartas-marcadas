class_name SecaoItens
extends SecaoLoja
## Melhorias permanentes da run: vida máxima e força (dano).
## O preço sobe a cada compra do mesmo item (ver Run.preco_item_*).

var _fileira_itens: HBoxContainer


func _ready() -> void:
	_titulo("Melhorias permanentes")
	_fileira_itens = _fileira()


func atualizar() -> void:
	_limpar(_fileira_itens)

	var preco_vida := Run.preco_item_vida()
	var preco_forca := Run.preco_item_forca()

	var vida_antes := Run.vida_maxima_jogador()
	var vida_depois := int(round(Run.VIDA_BASE * Run.multiplicador_vida * Run.BONUS_VIDA))
	var b_vida := _botao(
		"Vida +%d%%\n%d$" % [_pct(Run.BONUS_VIDA), preco_vida],
		"Vida máxima: %d → %d\nA vida atual sobe junto." % [vida_antes, vida_depois],
		Run.dinheiro < preco_vida)
	b_vida.pressed.connect(_comprar_vida)
	_fileira_itens.add_child(b_vida)

	var b_forca := _botao(
		"Força +%d%%\n%d$" % [_pct(Run.BONUS_FORCA), preco_forca],
		"Dano: x%.2f → x%.2f" % [Run.multiplicador_dano, Run.multiplicador_dano * Run.BONUS_FORCA],
		Run.dinheiro < preco_forca)
	b_forca.pressed.connect(_comprar_forca)
	_fileira_itens.add_child(b_forca)


func _pct(bonus: float) -> int:
	return int(round((bonus - 1.0) * 100.0))


func _comprar_vida() -> void:
	if Run.comprar_item_vida():
		mudou.emit()


func _comprar_forca() -> void:
	if Run.comprar_item_forca():
		mudou.emit()
