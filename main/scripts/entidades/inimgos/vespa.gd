extends CharacterBody2D
@onready var area_corpo: Area2D = $AreaCorpo
@onready var area_ferrao: Area2D = $AreaFerrao
@onready var dano: AudioStreamPlayer2D = $dano
@onready var movendo: AudioStreamPlayer2D = $movendo

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_deteccao: Area2D = $AreaDeteccao

@export var gravidade: float = 980.0
@export var velocidade_patrulha: float = 40.0
@export var velocidade_perseguicao: float = 200.0

@export var distancia_patrulha: float = 30.0

var perseguindo: bool = false
var player: CharacterBody2D = null

var posicao_inicial: Vector2
var direcao_patrulha: float = 1.0

@export var velocidade_ataque: float = 300.0
@export var distancia_ataque: float = 300.0
@export var duracao_ataque: float = 0.4
@export var intervalo_ataque: float = 1.5

var atacando: bool = false
var direcao_ataque: Vector2 = Vector2.ZERO

var tempo_ataque: float = 0.0
var tempo_intervalo: float = 0.0

@export var dano_contato: int = 1
@export var intervalo_dano: float = 1.0

var tempo_ate_dano: float = 0.0
var player_em_contato: bool = false

@export var vida_maxima: int = 3
@export var forca_knockback_x: float = 400.0
@export var forca_knockback_y: float = -80.0

var vida_atual: int
var recebendo_dano: bool = false
var morrendo: bool = false

func _ready() -> void:
	vida_atual = vida_maxima
	posicao_inicial = global_position

	area_deteccao.body_entered.connect(_on_area_deteccao_body_entered)
	area_deteccao.body_exited.connect(_on_area_deteccao_body_exited)



func receber_dano(quantidade: int = 1) -> void:
	if vida_atual <= 0 or recebendo_dano or morrendo:
		return
	
	dano.play()

	vida_atual = max(vida_atual - quantidade, 0)

	print("Vida da Vespa: ", vida_atual)

	if vida_atual <= 0:
		morrer()
	else:
		recebendo_dano = true

		# Interrompe a investida e a perseguição
		atacando = false

		var player = get_tree().get_first_node_in_group("Player")

		if player:
			var direcao_knockback = signf(
				global_position.x - player.global_position.x
			)

			if direcao_knockback == 0:
				direcao_knockback = 1
			
			print(direcao_knockback)
			print(forca_knockback_x)

			velocity.x = direcao_knockback * forca_knockback_x

		velocity.y = forca_knockback_y

		anim.play("dano")
		
func morrer() -> void:
	morrendo = true
	recebendo_dano = false
	atacando = false

	velocity = Vector2.ZERO

	# Desativa as colisões
	$CollisionShape2D.set_deferred("disabled", true)

	$AreaDeteccao.set_deferred("monitoring", false)
	$AreaCorpo.set_deferred("monitoring", false)
	$AreaFerrao.set_deferred("monitoring", false)

	anim.play("morrendo")

func _physics_process(delta: float) -> void:
	tempo_ate_dano = maxf(tempo_ate_dano - delta, 0.0)
	if morrendo:
		return

	if recebendo_dano:
		velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
		velocity.y += gravidade * delta

		move_and_slide()
		return
	if atacando:
		executar_ataque(delta)
	elif perseguindo and is_instance_valid(player):
		perseguir_player(delta)
	else:
		patrulhar(delta)
	
	move_and_slide()
	verificar_contato()
	causar_dano()

	

func perseguir_player(delta: float) -> void:
	if recebendo_dano:
		return
	if not is_instance_valid(player):
		return
	movendo.play()
	tempo_intervalo = max(tempo_intervalo - delta, 0.0)

	var distancia = global_position.distance_to(player.global_position)

	if distancia <= distancia_ataque and tempo_intervalo <= 0.0:
		iniciar_ataque()
		return

	var direcao = global_position.direction_to(player.global_position)

	velocity = direcao * velocidade_perseguicao

	if direcao.x > 0:
		anim.flip_h = true
	elif direcao.x < 0:
		anim.flip_h = false

	anim.play("voando")

func patrulhar(delta: float) -> void:

	var distancia_x = global_position.x - posicao_inicial.x
	
	if abs(distancia_x) >= distancia_patrulha:
		direcao_patrulha *= -1

	velocity.x = direcao_patrulha * velocidade_patrulha

	# Pequena movimentação vertical
	var distancia_y = global_position.y - posicao_inicial.y

	if abs(distancia_y) >= distancia_patrulha:
		velocity.y = -sign(distancia_y) * velocidade_patrulha
	else:
		velocity.y = sin(Time.get_ticks_msec() / 400.0) * velocidade_patrulha

	anim.play("voando")
	
	

func verificar_contato() -> void:
	if tempo_ate_dano > 0:
		return

	var areas = [area_corpo, area_ferrao]

	for area in areas:
		for corpo in area.get_overlapping_bodies():

			var health_component = corpo.get_node_or_null("HealthComponent")

			if health_component and health_component.has_method("receber_dano"):

				var direcao_recuo: float = signf(
					corpo.global_position.x - global_position.x
				)

				if direcao_recuo == 0:
					direcao_recuo = 1

				health_component.receber_dano(
					dano_contato,
					direcao_recuo
				)

				tempo_ate_dano = intervalo_dano
				return


func causar_dano() -> void:
	if tempo_ate_dano > 0:
		return

	var players = get_tree().get_nodes_in_group("Player")

	for alvo in players:
		if not alvo is CharacterBody2D:
			continue

		var encostou_corpo = $AreaCorpo.overlaps_body(alvo)
		var encostou_ferrao = $AreaFerrao.overlaps_body(alvo)

		if encostou_corpo or encostou_ferrao:
			var health_component = alvo.get_node_or_null("HealthComponent")

			if health_component:
				var direcao_recuo = sign(alvo.global_position.x - global_position.x)

				if direcao_recuo == 0:
					direcao_recuo = 1

				health_component.receber_dano(dano_contato, direcao_recuo)
				tempo_ate_dano = intervalo_dano
				return



func iniciar_ataque() -> void:
	atacando = true
	tempo_ataque = duracao_ataque

	# Guarda a direção da Lucy no momento do ataque
	direcao_ataque = global_position.direction_to(player.global_position)

	if direcao_ataque.x > 0:
		anim.flip_h = true
	elif direcao_ataque.x < 0:
		anim.flip_h = false

	anim.play("voando_atacando")

func executar_ataque(delta: float) -> void:
	tempo_ataque -= delta

	velocity = direcao_ataque * velocidade_ataque

	if tempo_ataque <= 0.0:
		atacando = false
		tempo_intervalo = intervalo_ataque

func _on_area_deteccao_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player = body
		perseguindo = true


func _on_area_deteccao_body_exited(body: Node2D) -> void:
	if body == player:
		perseguindo = false
		player = null


func _on_area_corpo_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player_em_contato = true


func _on_area_corpo_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player_em_contato = false


func _on_area_ferrao_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player_em_contato = true


func _on_area_ferrao_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player_em_contato = false


func _on_animated_sprite_2d_animation_finished() -> void:
	match anim.animation:
		"dano":
			recebendo_dano = false

		"morrendo":
			queue_free()
