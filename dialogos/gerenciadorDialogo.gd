class_name GerenciadorDialogos
extends Node

signal dialogo_concluido

enum Momento {
	ABERTURA,
	ANTES_BOSS,
	ENCERRAMENTO
}

@export var caixa_dialogo: CanvasLayer

func _ready() -> void:
	caixa_dialogo.dialogo_finalizado.connect(
		dialogo_concluido.emit
	)

func iniciar_dialogo(ato_atual: Run.Ato, momento: Momento) -> bool:
	var dialogos: Array[Dictionary] = []

	match ato_atual:
		Run.Ato.ATO_1:
			match momento:
				Momento.ABERTURA:
					dialogos = Dialogos.ATO1_ABERTURA
				Momento.ANTES_BOSS:
					dialogos = Dialogos.ATO1_HIDRA
				Momento.ENCERRAMENTO:
					dialogos = Dialogos.ATO1_PROMETEU

		Run.Ato.ATO_2:
			match momento:
				Momento.ABERTURA:
					dialogos = Dialogos.ATO2_HERMES
				Momento.ANTES_BOSS:
					dialogos = Dialogos.ATO2_DEMETER

		Run.Ato.ATO_3:
			match momento:
				Momento.ABERTURA:
					dialogos = Dialogos.ATO3_ABERTURA
				Momento.ANTES_BOSS:
					dialogos = Dialogos.ATO3_ZEUS
				Momento.ENCERRAMENTO:
					dialogos = Dialogos.ATO3_FINAL

	if dialogos.is_empty():
		return false

	caixa_dialogo.iniciar_dialogo(dialogos)
	return true
