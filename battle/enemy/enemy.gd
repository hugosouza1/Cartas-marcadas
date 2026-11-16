class_name Entity
extends Control

signal morreu(entidade: Entity)

class DamageInfo:
	var tipo: CardData.Naipe = CardData.Naipe.FOGO
	var quantidade: int = 0

	func _init(elemento: CardData.Naipe, valor: int) -> void:
		tipo = elemento
		quantidade = valor

@onready var _nome: Label = %Nome
@onready var _imagem: TextureRect = $VBoxContainer/Imagem
@onready var _barra: ProgressBar = %Vida
@onready var _lbl_vida: Label = %LabelVida
@onready var _lbl_intencao: Label = get_node_or_null("%Intencao")

var dados: EnemyData
var comportamento: EnemyComportamento
var _vida: int
var _vida_max: int
var ataque := 2
var armadura := 0
var turno_atual := 0

# Dicionário de status integrado (compatível com os Jokers elementais)
var status := {
	"congelado": 0,
	"atraso": 0,
	"fraco": false,
	"fator_fraco": 1.0,
	"queima_dano": 0,
	"queima_turnos": 0,
}

func configurar_com_dados(d: EnemyData, mult_vida: float = 1.0) -> void:
	dados = d
	comportamento = d.comportamento.duplicate() if d.comportamento else EnemyComportamento.new()
	ataque = d.ataque
	configurar(d.nome, int(round(d.vida_max * mult_vida)), d.arte)
	comportamento.ao_iniciar_batalha(self, {"inimigo": self})

func configurar(nome: String, vida: int, textura: Texture2D = null) -> void:
	_vida_max = vida
	_vida = vida
	_nome.text = nome
	if textura:
		_imagem.texture = textura
	_atualizar_barra()

func definir_intencao(texto: String) -> void:
	if _lbl_intencao:
		_lbl_intencao.text = texto

# Aceita DamageInfo (novo) ou int (jokers antigos que chamam receber_dano(valor, ctx)).
func receber_dano(info, ctx: Dictionary = {}) -> void:
	if _vida <= 0:
		return
	var dano_final: int = info.quantidade if info is DamageInfo else int(info)
	if comportamento:
		dano_final = comportamento.ao_receber_dano(self, dano_final, ctx)
	if armadura > 0:
		var absorvido := mini(armadura, dano_final)
		armadura -= absorvido
		dano_final -= absorvido
	_vida = maxi(_vida - dano_final, 0)
	_atualizar_barra()
	if _vida == 0:
		morreu.emit(self)

func curar(valor: int) -> void:
	if _vida <= 0:
		return
	_vida = mini(_vida + valor, _vida_max)
	_atualizar_barra()

func adicionar_armadura(valor: int) -> void:
	armadura += valor
	_atualizar_barra()

func zerar_armadura() -> void:
	armadura = 0
	_atualizar_barra()

# Métodos chamados diretamente pelos Jokers elementais
func queimar(dano: float, turnos: int) -> void:
	status.queima_dano = int(dano)
	status.queima_turnos = turnos

func adicionar_queimadura(dano: int, turnos: int = 3) -> void:
	status.queima_dano += dano
	status.queima_turnos = maxi(status.queima_turnos, turnos)

func congelar(turnos: int) -> void:
	status.congelado = maxi(status.congelado, turnos)

func atrasar_ataque(rodadas: int) -> void:
	status.atraso += rodadas

func enfraquecer_proximo_ataque(fator: float) -> void:
	status.fraco = true
	status.fator_fraco = fator

func _atualizar_barra() -> void:
	_barra.max_value = _vida_max
	_barra.value = _vida
	var txt_armadura := " (+%d)" % armadura if armadura > 0 else ""
	_lbl_vida.text = "%d / %d%s" % [maxi(_vida, 0), _vida_max, txt_armadura]
