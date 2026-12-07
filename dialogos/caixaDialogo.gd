extends CanvasLayer

@onready var textbox_container = $TextboxContainer
@onready var start_symbol = $TextboxContainer/MarginContainer/HBoxContainer/Start
@onready var texto = $TextboxContainer/MarginContainer/HBoxContainer/Text
@onready var end_symbol = $TextboxContainer/MarginContainer/HBoxContainer/End
@onready var character_portrait = $CharacterPortrait
@onready var nome_personagem = $Nome

const FONTE_PADRAO = "res://assets/fonts/Born2bSportyV2.ttf"

var current_tween: Tween
const CHAR_READ_RATE = 0.05

enum Estado {
	IDLE,
	ESCREVENDO,
	FINALIZADO
}

var estado_atual = Estado.IDLE

var fila_dialogo: Array[Dictionary] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("Estado inicial: IDLE")
	esconder_dialogo()
	adicionar_dialogo("Topera", "Um segundo placeholder aparece!", "res://assets/sprites/enemy/topera.png")
	adicionar_dialogo("Jogador", "Seguido por um terceiro placeholder....")
	adicionar_dialogo("???", "E aquilo é UM QUARTO PLACEHOLDER?!", "res://assets/sprites/enemy/topera.png", "res://assets/fonts/Adventurer.ttf")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	match estado_atual:
		Estado.IDLE:
			if !fila_dialogo.is_empty():
				mostrar_dialogo()
		Estado.ESCREVENDO:
			if Input.is_action_just_pressed("ui_accept"):
				current_tween.kill()
				texto.visible_ratio = 1.0
				ao_acabar_escrever()
		Estado.FINALIZADO:
			if Input.is_action_just_pressed("ui_accept"):
				mudar_estado(Estado.IDLE)
				esconder_dialogo()

func esconder_dialogo():
	start_symbol.text = ""
	end_symbol.text = ""
	texto.text = ""
	nome_personagem.text = ""
	character_portrait.texture = null
	trocar_fonte(FONTE_PADRAO)
	
	textbox_container.hide()
	mudar_estado(Estado.IDLE)

func mostrar_dialogo():
	var dialogo_atual = fila_dialogo.pop_front()

	nome_personagem.text = dialogo_atual["nome"]

	texto.text = dialogo_atual["texto"]

	trocar_sprite(dialogo_atual["sprite"])

	trocar_fonte(dialogo_atual["fonte"])
	
	mudar_estado(Estado.ESCREVENDO)
	if current_tween:
		current_tween.kill()
	
	start_symbol.text = "*"
	texto.visible_ratio = 0.0
	
	textbox_container.show()
	
	current_tween  = create_tween()
	current_tween .set_trans(Tween.TRANS_LINEAR)

	var duracao = texto.get_total_character_count() * CHAR_READ_RATE
	
	current_tween .tween_property(texto, "visible_ratio", 1.0, duracao)
	current_tween.finished.connect(ao_acabar_escrever)

func trocar_sprite(caminho: String = ""):
	if caminho == "":
		character_portrait.texture = null
		return

	var novo_sprite = load(caminho) as Texture2D

	if novo_sprite == null:
		push_warning("Não foi possível carregar o sprite: " + caminho)
		character_portrait.texture = null
		return

	character_portrait.texture = novo_sprite
	
func trocar_fonte(caminho: String = ""):
	var caminho_fonte = FONTE_PADRAO if caminho == "" else caminho
	var nova_fonte = load(caminho_fonte) as Font

	if nova_fonte == null:
		push_error("Não foi possível carregar a fonte: " + caminho_fonte)
		nova_fonte = load(FONTE_PADRAO) as Font

	if nova_fonte != null:
		texto.add_theme_font_override("font", nova_fonte)

func adicionar_dialogo(nome: String, texto: String, sprite: String = "", fonte: String = ""):
	fila_dialogo.append({
		"nome": nome,
		"texto": texto,
		"sprite": sprite,
		"fonte": fonte
	})
	
func adicionar_dialogos(dialogos: Array[Dictionary]):
	fila_dialogo.append_array(dialogos)
	
func mudar_estado(prox_estado: Estado):
	estado_atual = prox_estado
	match estado_atual:
		Estado.IDLE:
			print("Mudou para o estado: IDLE")
		Estado.ESCREVENDO:
			print("Mudou para o estado: ESCREVENDO")
		Estado.FINALIZADO:
			print("Mudou para o estado: FINALIZADO")
	
func ao_acabar_escrever():
	end_symbol.text = "V"
	mudar_estado(Estado.FINALIZADO)
