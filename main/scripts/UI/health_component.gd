
extends Node
@onready var lucy_anim: AnimatedSprite2D = $"../AnimatedSprite2D"

signal vida_alterada(vida_atual: int, vida_maxima: int)
signal morreu

@export var vida_maxima: int = 4
@export var tempo_invulnerabilidade: float = 1.0

var vida_atual: int
var invulneravel: bool = false


func _ready() -> void:
	vida_atual = GameManager.vida_lucy
	vida_alterada.emit(vida_atual, vida_maxima)

signal dano_recebido(direcao_impacto: float)

func receber_dano(
	quantidade: int = 1,
	direcao_impacto: float = 0.0
) -> void:
	if invulneravel or vida_atual <= 0 or quantidade <= 0:
		return

	invulneravel = true
	vida_atual = max(vida_atual - quantidade, 0)
	GameManager.vida_lucy = vida_atual
	
	vida_alterada.emit(vida_atual, vida_maxima)
	dano_recebido.emit(direcao_impacto)

	if vida_atual <= 0:
		morreu.emit()
		return

	lucy_anim.modulate.a = 0.8
	await get_tree().create_timer(tempo_invulnerabilidade).timeout
	lucy_anim.modulate.a = 1.0
	invulneravel = false

func curar(quantidade: int = 1) -> void:
	if vida_atual <= 0 or quantidade <= 0:
		return

	vida_atual = min(vida_atual + quantidade, vida_maxima)
	GameManager.vida_lucy = vida_atual
	vida_alterada.emit(vida_atual, vida_maxima)


func restaurar_vida() -> void:
	vida_atual = vida_maxima
	GameManager.vida_lucy = vida_atual
	invulneravel = false
	vida_alterada.emit(vida_atual, vida_maxima)
