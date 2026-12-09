class_name Entity
extends Control

signal morreu(entidade: Entity)

class DamageInfo:
	var tipo: TipoDano = TipoDano.FISICO
	var quantidade: int = 0

	func _init(elemento: TipoDano, valor: int) -> void:
		tipo = elemento
		quantidade = valor

enum TipoDano {
	FOGO,
	GELO,
	VENTO,
	RAIO,
	FISICO
}

@onready var _nome: Label = %Nome
@onready var _imagem: TextureRect = $VBoxContainer/Imagem
@onready var _barra: ProgressBar = %Vida
@onready var _lbl_vida: Label = %LabelVida
@onready var _lbl_intencao: Label = get_node_or_null("%Intencao")
@onready var _lbl_status: Label = %Status

var dados: EnemyData
var comportamento: EnemyComportamento
var _vida: int
var _vida_max: int
var ataque := 2
var armadura := 0
var turno_atual := 0

var status := {
	"congelado": 0,
	"atraso": 0,
	"fraco": false,
	"fator_fraco": 1.0,
	"queima_dano": 0,
	"queima_turnos": 0,
}

var resistencia_fogo := 1.0
var resistencia_gelo := 1.0
var resistencia_vento := 1.0
var resistencia_raio := 1.0


func _ready() -> void:
	_configurar_qualidade_imagem()
	_estilizar_barra()


func _configurar_qualidade_imagem() -> void:
	if is_instance_valid(_imagem):
		_imagem.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func escalar(f: float) -> void:
	ataque = int(round(ataque * f))
	_vida_max = int(round(_vida_max * f))
	_vida = _vida_max
	_atualizar_barra()


func _estilizar_barra() -> void:
	if not is_instance_valid(_barra):
		return

	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.12, 0.12, 0.16, 0.85)
	fundo.set_corner_radius_all(4)
	fundo.set_border_width_all(1)
	fundo.border_color = Color(0, 0, 0, 0.9)

	var preenchimento := StyleBoxFlat.new()
	preenchimento.bg_color = Color(0.85, 0.18, 0.22, 1.0)
	preenchimento.set_corner_radius_all(4)

	_barra.add_theme_stylebox_override("background", fundo)
	_barra.add_theme_stylebox_override("fill", preenchimento)

func configurar_com_dados(d: EnemyData, mult_vida: float = 1.0) -> void:
	dados = d
	comportamento = d.comportamento.duplicate() if d.comportamento else EnemyComportamento.new()
	ataque = d.ataque
	configurar(d.nome, int(round(d.vida_max * mult_vida)), d.arte)
	comportamento.ao_iniciar_batalha(self, {"inimigo": self})

func configurar(nome: String, vida: int, textura: Texture2D = null) -> void:
	_vida_max = vida
	_vida = vida

	if is_instance_valid(_nome):
		_nome.text = nome

	if textura != null and is_instance_valid(_imagem):
		_configurar_qualidade_imagem()
		_imagem.texture = textura

	_atualizar_barra()
	_atualizar_status()


func sincronizar_vida_run() -> void:
	if dados == null:
		Run.registrar_vida_jogador(_vida)


func definir_intencao(texto: String) -> void:
	if is_instance_valid(_lbl_intencao):
		_lbl_intencao.text = texto


func receber_dano(info, ctx: Dictionary = {}) -> void:
	if _vida <= 0:
		return
	var dano_final: int = info.quantidade if info is DamageInfo else int(info)
	if comportamento:
		dano_final = comportamento.ao_receber_dano(self, dano_final, ctx)

	var tipo_dano: TipoDano = info.tipo if info is DamageInfo else TipoDano.FISICO

	match tipo_dano:
		TipoDano.FOGO:
			dano_final = int(round(dano_final * resistencia_fogo))
		TipoDano.GELO:
			dano_final = int(round(dano_final * resistencia_gelo))
		TipoDano.VENTO:
			dano_final = int(round(dano_final * resistencia_vento))
		TipoDano.RAIO:
			dano_final = int(round(dano_final * resistencia_raio))

	var absorvido := 0
	if armadura > 0 && tipo_dano != TipoDano.VENTO:
		absorvido = mini(armadura, dano_final)
		armadura -= absorvido
		dano_final -= absorvido

	_vida = maxi(_vida - dano_final, 0)
	sincronizar_vida_run()
	_atualizar_barra()

	if dano_final > 0:
		_animar_impacto(Color(1.0, 0.25, 0.25))
		_mostrar_texto_flutuante("-%d" % dano_final, Color(1.0, 0.3, 0.3))
	elif absorvido > 0:
		_animar_impacto(Color(0.4, 0.8, 1.0))
		_mostrar_texto_flutuante("Bloqueado!", Color(0.5, 0.85, 1.0))

	if _vida == 0:
		morreu.emit(self)


func curar(valor: int) -> void:
	if _vida <= 0 or valor <= 0:
		return
	_vida = mini(_vida + valor, _vida_max)
	_atualizar_barra()
	_animar_impacto(Color(0.35, 1.0, 0.45))
	_mostrar_texto_flutuante("+%d" % valor, Color(0.4, 1.0, 0.5))
	sincronizar_vida_run()


func definir_vida_atual(valor: int) -> void:
	_vida = clampi(valor, 0, _vida_max)
	_atualizar_barra()
	sincronizar_vida_run()


func adicionar_armadura(valor: int) -> void:
	if valor <= 0:
		return
	armadura += valor
	_atualizar_barra()
	_mostrar_texto_flutuante("+%d Escudo" % valor, Color(0.45, 0.85, 1.0))


func zerar_armadura() -> void:
	armadura = 0
	_atualizar_barra()


func animar_ataque(direcao_y: float = 22.0) -> void:
	if not is_instance_valid(_imagem):
		return
	var pos_original := _imagem.position
	var tw := create_tween()
	tw.tween_property(_imagem, "position:y", pos_original.y + direcao_y, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_imagem, "position:y", pos_original.y, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _animar_impacto(cor_flash: Color) -> void:
	if not is_instance_valid(_imagem):
		return
	var pos_original := _imagem.position
	var tw := create_tween()
	tw.tween_property(_imagem, "modulate", cor_flash, 0.06)
	tw.parallel().tween_property(_imagem, "position:x", pos_original.x - 6.0, 0.05)
	tw.tween_property(_imagem, "position:x", pos_original.x + 6.0, 0.06)
	tw.tween_property(_imagem, "position:x", pos_original.x, 0.05)
	tw.parallel().tween_property(_imagem, "modulate", Color.WHITE, 0.14)


func _mostrar_texto_flutuante(texto: String, cor: Color) -> void:
	var lbl := Label.new()
	lbl.text = texto
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", cor)
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.z_index = 20
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lbl)

	lbl.position = Vector2(size.x * 0.5 - 45.0, 12.0)
	var tw := create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 38.0, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.65).set_delay(0.15)
	tw.tween_callback(lbl.queue_free)


func queimar(dano: float, turnos: int) -> void:
	status.queima_dano = int(dano)
	status.queima_turnos = turnos
	_atualizar_status()


func adicionar_queimadura(dano: int, turnos: int = 3) -> void:
	status.queima_dano += dano
	status.queima_turnos = maxi(status.queima_turnos, turnos)
	_atualizar_status()


func congelar(turnos: int) -> void:
	status.congelado = maxi(status.congelado, turnos)
	_atualizar_status()


func atrasar_ataque(rodadas: int) -> void:
	status.atraso += rodadas
	_atualizar_status()


func enfraquecer_proximo_ataque(fator: float) -> void:
	status.fraco = true
	status.fator_fraco = fator


func _atualizar_barra() -> void:
	if is_instance_valid(_barra):
		_barra.max_value = _vida_max
		_barra.value = _vida

	if is_instance_valid(_lbl_vida):
		var txt_armadura := " (+%d)" % armadura if armadura > 0 else ""
		_lbl_vida.text = "%d / %d%s" % [maxi(_vida, 0), _vida_max, txt_armadura]


func _atualizar_status() -> void:
	if not is_instance_valid(_lbl_status):
		return

	var efeitos: Array[String] = []

	if status.congelado > 0:
		efeitos.append("Congelado: %d" % status.congelado)

	if status.atraso > 0:
		efeitos.append("Atraso: %d" % status.atraso)

	if status.fraco:
		efeitos.append("Enfraquecido")

	if status.queima_turnos > 0:
		efeitos.append(
			"Queimadura: %d (%d turnos)" %
			[status.queima_dano, status.queima_turnos]
		)
		
	var resistencias := {
	"Fogo": resistencia_fogo,
	"Gelo": resistencia_gelo,
	"Vento": resistencia_vento,
	"Raio": resistencia_raio
	}

	for elemento in resistencias:
		var modificador: float = resistencias[elemento] - 1.0

		if not is_zero_approx(modificador):
			var sinal := "+" if modificador > 0 else ""

			efeitos.append(
				"Mod resistência %s: %s%.2f" %
				[elemento, sinal, modificador]
			)

	_lbl_status.text = "\n".join(efeitos)


func animar_ataque_contra(alvo: Control) -> void:
	if not is_instance_valid(_imagem) or not is_instance_valid(alvo):
		return

	var centro_origem := global_position + size / 2.0
	var centro_alvo := alvo.global_position + alvo.size / 2.0

	# Converte a direção global para o espaço local da imagem.
	var pai_imagem := _imagem.get_parent() as CanvasItem
	if pai_imagem == null:
		return

	var origem_local: Vector2 = pai_imagem.get_global_transform_with_canvas().affine_inverse() * centro_origem
	var alvo_local: Vector2 = pai_imagem.get_global_transform_with_canvas().affine_inverse() * centro_alvo
	var direcao_local: Vector2 = (alvo_local - origem_local).normalized()

	var pos_original := _imagem.position
	var escala_original := _imagem.scale

	var deslocamento := direcao_local * 22.0

	var tw := create_tween()

	# Investida.
	tw.tween_property(
		_imagem,
		"position",
		pos_original + deslocamento,
		0.10
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# Pequeno impacto visual.
	tw.parallel().tween_property(
		_imagem,
		"scale",
		escala_original * 1.08,
		0.10
	)

	# Retorno.
	tw.tween_property(
		_imagem,
		"position",
		pos_original,
		0.16
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	tw.parallel().tween_property(
		_imagem,
		"scale",
		escala_original,
		0.16
	)
