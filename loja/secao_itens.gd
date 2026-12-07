class_name SecaoItens
extends SecaoLoja
## Itens da loja: melhorias permanentes (vida máx. e força) e curas (fraca, média, forte).
## Os preços e percentuais ficam no Run (preco_item_*, CURAS).

var _fileira_itens: HBoxContainer
var _lbl_cura: Label
var _fileira_cura: HBoxContainer


func _ready() -> void:
	_titulo("Melhorias permanentes")
	_fileira_itens = _fileira()
	_lbl_cura = _titulo("Cura")
	_fileira_cura = _fileira()


func atualizar() -> void:
	_atualizar_melhorias()
	_atualizar_curas()


func _atualizar_melhorias() -> void:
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


func _atualizar_curas() -> void:
	_limpar(_fileira_cura)

	var maxima := Run.vida_maxima_jogador()
	var atual := maxima if Run.vida_atual < 0 else Run.vida_atual
	var cheia := Run.vida_cheia()
	_lbl_cura.text = "Cura (vida %d/%d)" % [atual, maxima]

	for i in Run.CURAS.size():
		var c: Dictionary = Run.CURAS[i]
		var preco := Run.preco_cura(i)
		var cura := int(round(maxima * c["percentual"]))
		var dica := "Recupera até %d de vida." % cura
		if cheia:
			dica = "Sua vida já está cheia."
		var b := _botao(
			"%s\n%d%% · %d$" % [c["nome"], int(round(c["percentual"] * 100.0)), preco],
			dica,
			cheia or Run.dinheiro < preco)
		b.pressed.connect(_comprar_cura.bind(i))
		_fileira_cura.add_child(b)


func _pct(bonus: float) -> int:
	return int(round((bonus - 1.0) * 100.0))


func _comprar_vida() -> void:
	if Run.comprar_item_vida():
		mudou.emit()


func _comprar_forca() -> void:
	if Run.comprar_item_forca():
		mudou.emit()


func _comprar_cura(i: int) -> void:
	if Run.comprar_cura(i):
		mudou.emit()
