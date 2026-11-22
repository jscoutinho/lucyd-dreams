
extends Control
@onready var vida_1: AnimatedSprite2D = $Vida1
@onready var vida_2: AnimatedSprite2D = $Vida2
@onready var vida_3: AnimatedSprite2D = $Vida3
@onready var vida_4: AnimatedSprite2D = $Vida4

var vida_anterior: int = 4

func _ready() -> void:

	var jogador = get_tree().get_first_node_in_group("Player")

	if jogador == null:
		return

	var health = jogador.get_node_or_null("HealthComponent")

	if health == null:
		print("ERRO: HealthComponent não encontrado")
		return

	health.vida_alterada.connect(_on_vida_alterada)

	vida_anterior = GameManager.vida_lucy
	print(vida_anterior)
	inicializar_vida(vida_anterior)

func _on_vida_alterada(
	vida_atual: int,
	vida_maxima: int
) -> void:
	atualizar_vida(vida_atual)

func inicializar_vida(vida_atual: int) -> void:

	if vida_atual == 3:
		vida_4.play("saindo")
	elif vida_atual == 2:
		vida_4.play("saindo")
		vida_3.play("saindo")
	elif vida_atual == 1:
		vida_4.play("saindo")
		vida_3.play("saindo")
		vida_2.play("saindo")

func atualizar_vida(vida_atual: int) -> void:
	print(vida_atual)
	if vida_atual <= vida_anterior:
		# Perdeu vida
		if vida_atual == 3:
			vida_4.play("saindo")
		elif vida_atual == 2:
			vida_3.play("saindo")
		elif vida_atual == 1:
			vida_2.play("saindo")
		elif vida_atual == 0:
			vida_1.play("saindo")

	elif vida_atual > vida_anterior:
		# Recuperou vida
		if vida_atual == 4:
			vida_4.play("surgindo")
		elif vida_atual == 3:
			vida_3.play("surgindo")
		elif vida_atual == 2:
			vida_2.play("surgindo")
		elif vida_atual == 1:
			vida_1.play("surgindo")
			

	print(vida_anterior)
	print(vida_atual)
	GameManager.vida_lucy = vida_atual
	vida_anterior = vida_atual
