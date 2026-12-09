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
@onready var graph_view: Control = $Margem/Conteudo/GraphView


func atualizar(preview: Dictionary) -> void:
	var elemento = preview.get("elemento")
	var naipes = CardData.Naipe.keys()

	elemento_label.text = "Elemento: %s" % (
		naipes[elemento] if elemento is int and elemento >= 0 and elemento < naipes.size()
		else "Nenhum"
	)
	dano_label.text = "Dano p/ Acerto: %d" % preview.get("dano", 0)
	acertos_label.text = "Acertos: %d" % preview.get("acertos", 0)
	multiplicador_label.text = "Multiplicador: x%.2f" % preview.get("multiplicador", 1.0)
	dano_base.text = "Dano básico: %d" % preview.get("poder", 0)
	armadura_label.text = "Armadura: %d" % preview.get("armadura", 0)
	queimadura_label.text = "Queimadura: %d" % preview.get("queimadura", 0)

	if is_instance_valid(graph_view) and graph_view.has_method("atualizar"):
		graph_view.atualizar(
			preview.get("fogo", 0),
			preview.get("gelo", 0),
			preview.get("vento", 0),
			preview.get("raio", 0)
		)
