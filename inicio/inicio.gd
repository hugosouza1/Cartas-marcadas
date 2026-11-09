extends Control

func _ready():
	$BotaoJogar.pressed.connect(Run.nova_run)
