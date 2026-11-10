class_name EfeitoOpenSource
extends JokerEfeito

func preco_loja(preco: int) -> int:
	return int(preco * 0.75)

func rerolls_gratis() -> int:
	return 1
