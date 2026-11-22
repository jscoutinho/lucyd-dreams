extends CharacterBody2D
signal animation_finished_custom(animation_name: String)
@onready var passos: AudioStreamPlayer2D = $passos
@onready var pulo: AudioStreamPlayer2D = $pulo
@onready var caindo: AudioStreamPlayer2D = $caindo
@onready var ataque: AudioStreamPlayer2D = $ataque
@onready var dano: AudioStreamPlayer2D = $dano

@export var gravidade_pulo: float = 0.8
@export var multiplicador_pulo: float = 2.0
var proximo_ataque: int = 1

@export var forca_knockback_x: float = 600.0
@export var forca_knockback_y: float = -300.0
@export var coyote_time :float = 0.15
var coyote_timer : float = 0

@onready var health_component: Control = $HealthComponent

var attack_area_posicao_inicial: Vector2

enum PlayerState {
	IDLE,
	TRANSITION,
	WALK,
	STOP,
	JUMP,
	WAKE_UP,
	DIALOGUE,
	ATTACK,
	DAMAGE,
	DEAD
}

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_area: Area2D = $AttackArea


var alvos_atingidos: Array[Node2D] = []

const SPEED = 500.0
const JUMP_VELOCITY = -900.0
const GRAVITY_MULTIPLIER = 2.0

var status: PlayerState
var estado_anterior_ataque: PlayerState

func _ready() -> void:
	attack_area_posicao_inicial = attack_area.position

	attack_area.monitoring = false
	health_component.dano_recebido.connect(_on_dano_recebido)
	health_component.morreu.connect(_on_morreu)

	go_to_idle_state()


func _physics_process(delta: float) -> void:
	if status == PlayerState.DEAD:
		estado_morte(delta)
		move_and_slide()
		return

	if status == PlayerState.DAMAGE:
		if not is_on_floor():
			var multiplicador_gravidade = multiplicador_pulo

			if Input.is_action_pressed("ui_accept") and velocity.y < 0:
				multiplicador_gravidade = gravidade_pulo

			velocity += get_gravity() * GRAVITY_MULTIPLIER * multiplicador_gravidade * delta

		velocity.x = move_toward(
			velocity.x,
			0.0,
			1000.0 * delta
		)

		move_and_slide()
		return

	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer = maxf(coyote_timer - delta, 0.0)

	if status != PlayerState.WAKE_UP:
		var multiplicador_gravidade = multiplicador_pulo

		if Input.is_action_pressed("ui_accept") and velocity.y < 0 \
		and status != PlayerState.DIALOGUE:
			multiplicador_gravidade = gravidade_pulo

		velocity += get_gravity() * GRAVITY_MULTIPLIER * multiplicador_gravidade * delta

	if Input.is_action_just_pressed("atacar") \
	and status in [
		PlayerState.IDLE,
		PlayerState.TRANSITION,
		PlayerState.WALK,
		PlayerState.STOP,
		PlayerState.JUMP
	]:
		print("Estado atual: ", PlayerState.keys()[status])
		go_to_attack_state()

	match status:

		PlayerState.IDLE:
			idle_state()

		PlayerState.TRANSITION:
			transition_state()

		PlayerState.WALK:
			walk_state()

		PlayerState.STOP:
			stop_state()

		PlayerState.JUMP:
			jump_state()

		PlayerState.WAKE_UP:
			wake_up_state()

		PlayerState.DIALOGUE:
			dialogue_state()

		PlayerState.ATTACK:
			attack_state()

	
	move_and_slide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("curar"):
		var health_component = $HealthComponent
		health_component.curar(1)

# ==========================================
# ESTADOS
# ==========================================


func go_to_idle_state():
	status = PlayerState.IDLE
	velocity.x = 0
	anim.play("idle")
	passos.stop()


func go_to_transition_state():
	status = PlayerState.TRANSITION
	anim.play("transitioning")


func go_to_walk_state():
	status = PlayerState.WALK
	anim.play("walking")
	passos.play()


func go_to_stop_state():
	status = PlayerState.STOP
	anim.play("stop")
	passos.stop()

func go_to_jump_state():
	status = PlayerState.JUMP
	coyote_timer = 0.0
	anim.play("jump")
	velocity.y = JUMP_VELOCITY
	pulo.play()
	passos.stop()

func go_to_wake_up_state():
	status = PlayerState.WAKE_UP
	velocity = Vector2.ZERO
	anim.play("wake_up")
	passos.stop()


func go_to_dialogue_state():
	status = PlayerState.DIALOGUE
	anim.play("idle")
	passos.stop()
	
func go_to_attack_state():
	estado_anterior_ataque = status
	status = PlayerState.ATTACK

	alvos_atingidos.clear()
	atualizar_direcao_ataque()
	attack_area.monitoring = true
	passos.stop()

	if estado_anterior_ataque == PlayerState.JUMP:
		if proximo_ataque == 1:
			anim.play("ataque_pulando_1")
		else:
			anim.play("ataque_pulando_2")

	elif estado_anterior_ataque in [PlayerState.WALK, PlayerState.TRANSITION]:
		if proximo_ataque == 1:
			anim.play("ataque_andando_1")
		else:
			anim.play("ataque_andando_2")

	else:
		if proximo_ataque == 1:
			anim.play("ataque_1")
		else:
			anim.play("ataque_2")

	proximo_ataque = 2 if proximo_ataque == 1 else 1

func go_to_damage_state() -> void:
	dano.play()
	if status == PlayerState.DEAD:
		return

	status = PlayerState.DAMAGE
	velocity.x = 0
	anim.play("dano")


func go_to_dead_state() -> void:
	status = PlayerState.DEAD
	velocity = Vector2.ZERO
	attack_area.monitoring = false
	anim.play("die")

# ==========================================
# IDLE
# ==========================================

func idle_state():

	move()

	if Input.is_action_just_pressed("ui_accept") && coyote_timer>0:
		go_to_jump_state()
		return

	if velocity.x != 0:
		go_to_transition_state()
		return


# ==========================================
# ATTACK
# ==========================================
func attack_state():
	ataque.play()
	if estado_anterior_ataque == PlayerState.JUMP:

		# Mantém o controle horizontal no ar
		var direction := Input.get_axis("ui_left", "ui_right")

		if direction != 0:
			velocity.x = direction * SPEED
			anim.flip_h = direction < 0
			atualizar_direcao_ataque()

	elif estado_anterior_ataque in [
		PlayerState.WALK,
		PlayerState.TRANSITION
	]:
		# Mantém a movimentação durante o ataque correndo
		var direction := Input.get_axis("ui_left", "ui_right")

		if direction != 0:
			velocity.x = direction * SPEED
			anim.flip_h = direction < 0
			atualizar_direcao_ataque()
		else:
			velocity.x = move_toward(
				velocity.x,
				0.0,
				SPEED * 0.5
			)

	else:
		# Ataque parado
		velocity.x = 0.0
# ==========================================
# TRANSITION
# ==========================================

func transition_state():

	move()

	if Input.is_action_just_pressed("ui_accept") && coyote_timer>0:	
		go_to_jump_state()
		return

	if velocity.x == 0:
		go_to_idle_state()


# ==========================================
# WALK
# ==========================================

func walk_state():

	move()

	if Input.is_action_just_pressed("ui_accept") && coyote_timer>0:
		go_to_jump_state()
		return

	# Jogador soltou a tecla
	if Input.get_axis("ui_left", "ui_right") == 0:
		go_to_stop_state()
		return


# ==========================================
# STOP
# ==========================================

func stop_state():

	velocity.x = move_toward(velocity.x, 0, SPEED)

	# Permite pular durante a desaceleração
	if Input.is_action_just_pressed("ui_accept") && coyote_timer>0:
		go_to_jump_state()
		return

	# Caso o jogador volte a andar antes da animação terminar
	var direction := Input.get_axis("ui_left", "ui_right")

	if direction != 0:
		go_to_transition_state()
		return


# ==========================================
# JUMP
# ==========================================

func jump_state():

	move()

	if is_on_floor():
		caindo.play()
		if velocity.x == 0:
			go_to_idle_state()
		else:
			go_to_walk_state()


# ==========================================
# WAKE UP
# ==========================================

func wake_up_state():

	# Enquanto acorda, não pode andar
	velocity = Vector2.ZERO


# ==========================================
# DIALOGUE
# ==========================================

func dialogue_state():
	velocity.x = 0

func exit_dialogue():

	go_to_idle_state()


# ==========================================
# MOVIMENTO
# ==========================================

func move():

	var direction := Input.get_axis("ui_left", "ui_right")

	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if direction > 0:
		anim.flip_h = false

	elif direction < 0:
		anim.flip_h = true
		
	atualizar_direcao_ataque()


# ==========================================
# WAKE UP
# ==========================================

func play_wake_up() -> void:

	go_to_wake_up_state()


# ==========================================
# ANIMAÇÃO TERMINOU
# ==========================================

func _on_animated_sprite_2d_animation_finished() -> void:
	match anim.animation:
		"transitioning":
			if status == PlayerState.TRANSITION:
				if velocity.x != 0:
					go_to_walk_state()
				else:
					go_to_idle_state()

		"stop":
			if status == PlayerState.STOP:
				go_to_idle_state()

		"wake_up":
			if status == PlayerState.WAKE_UP:
				go_to_idle_state()

		"ataque_1","ataque_2", "ataque_andando_1","ataque_andando_2":
			if status == PlayerState.ATTACK:
				attack_area.monitoring = false

				var direction := Input.get_axis("ui_left", "ui_right")

				if direction != 0 and is_on_floor():
					go_to_walk_state()
				else:
					go_to_idle_state()

		"ataque_pulando_1", "ataque_pulando_2":
			if status == PlayerState.ATTACK:
				attack_area.monitoring = false

				if not is_on_floor():
					status = PlayerState.JUMP
					# Não altera a animação atual.
				else:
					go_to_idle_state()


		"dano":
			if status == PlayerState.DAMAGE:
				go_to_idle_state()

		"die":
			if status == PlayerState.DEAD:
				GameManager.spawn_marker = ""
				GameManager.came_from = ""
				get_tree().call_deferred("change_scene_to_file", "res://scenes/UI/morte.tscn")

	animation_finished_custom.emit(anim.animation)

func estado_morte(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * GRAVITY_MULTIPLIER * delta

func _on_dano_recebido(direcao_impacto: float = 0.0) -> void:
	go_to_damage_state()

	var direcao := direcao_impacto

	# Se o dano não informar a direção, usa a orientação da Lucy.
	if direcao == 0.0:
		direcao = 1.0 if anim.flip_h else -1.0

	velocity.x = direcao * forca_knockback_x
	velocity.y = forca_knockback_y

		
func _on_morreu() -> void:
	go_to_dead_state()


func _on_attack_area_body_entered(body: Node2D) -> void:
	print("Área de ataque detectou: ", body.name)
	if status != PlayerState.ATTACK:
		return

	if body in alvos_atingidos:
		return

	if body.has_method("receber_dano"):
		alvos_atingidos.append(body)
		body.receber_dano(1)
		
func atualizar_direcao_ataque() -> void:
	if anim.flip_h:
		attack_area.position.x = -abs(attack_area_posicao_inicial.x)
	else:
		attack_area.position.x = abs(attack_area_posicao_inicial.x)
