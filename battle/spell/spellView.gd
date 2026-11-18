class_name SpellView
extends PanelContainer

signal cast_pressed

@onready var elemento_label: Label = $Margem/Conteudo/Elemento
@onready var dano_label: Label = $Margem/Conteudo/Dano
@onready var dano_base: Label = $Margem/Conteudo/DanoBase
@onready var acertos_label: Label = $Margem/Conteudo/NumAcertos
@onready var multiplicador_label: Label = $Margem/Conteudo/Multiplicador
@onready var armadura_label: Label = $Margem/Conteudo/Armadura
@onready var queimadura_label: Label = $Margem/Conteudo/Queimadura

func atualizar(preview: Dictionary) -> void:
	print("------VIEW-------")
	print("Elemento: ", preview.get("elemento", "Nenhum"))
	print("Dano: ", preview.get("dano", 0))
	print("Acertos: ", preview.get("acertos", 0))
	print("Multiplicador: ", preview.get("multiplicador", "Nenhum"))
	print("dano básico: ", preview.get("poder", "Nenhum"))
	print("armadura: ", preview.get("armadura", "Nenhum"))
	print("armadura: ", preview.get("queimadura", "Nenhum"))
	print("------------------")
	
	elemento_label.text = "Elemento: %s" % preview.get("elemento", "Nenhum")
	dano_label.text = "Dano p/ Acerto: %d" % preview.get("dano", 0)
	acertos_label.text = "Acertos: %d" % preview.get("acertos", 0)
	multiplicador_label.text = "Multiplicador: x%.2f" % preview.get("multiplicador", 1.0)
	dano_base.text = "dano básico: %d" % preview.get("poder", 0)
	armadura_label.text = "armadura: %d" % preview.get("armadura", 0)
	queimadura_label.text = "queimadura: %d" % preview.get("queimadura", 0)
