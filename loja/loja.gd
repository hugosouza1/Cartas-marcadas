extends Control
## Orquestrador: não tem regra de compra. Só liga os sinais das seções,
## redesenha tudo quando algo muda e cuida do dinheiro e do botão de sair.

@onready var dinheiro: Label = %Dinheiro
@onready var secoes := [%SecaoCartas, %SecaoJokers, %SecaoItens, %Vender]   # todos herdam SecaoLoja


func _ready() -> void:
	for s in secoes:
		s.mudou.connect(atualizar_tudo)
	%BotaoSair.pressed.connect(Run.sair_da_loja)
	atualizar_tudo()


func atualizar_tudo() -> void:
	dinheiro.text = "%d$" % Run.dinheiro
	for s in secoes:
		s.atualizar()
