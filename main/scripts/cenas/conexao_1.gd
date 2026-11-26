extends Control

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var lucy: CharacterBody2D = $Parallaxes/Lucy_fora
@onready var spawn_bd: Marker2D = $Spawns/SpawnBD
@onready var spawn_be: Marker2D = $Spawns/SpawnBE
@onready var health_component: Control = $Parallaxes/Lucy_fora/HealthComponent
@onready var spawn_esquerda: Marker2D = $Spawns/SpawnEsquerda
@onready var agua: AudioStreamPlayer = $agua
@onready var bosque: Label = $"CanvasLayer/o bosque"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if GameManager.linguagem == 0:
		bosque.text = "O Bosque"
	elif GameManager.linguagem == 1:
		bosque.text = "The Woods"
	MusicManager.tocar_musica(load("res://assets/msc/sfx/adventure_dreams.mp3"))
	if GameManager.came_from == "conexao2":
		lucy.global_position = spawn_esquerda.global_position
		anim.play("fade_out")
	else:
		anim.play("fade_out_nome")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_body_entered(body: Node2D) -> void:
	anim.play("fade_in_dir")

func ir_direita():
	GameManager.came_from = "conexao1"
	get_tree().call_deferred("change_scene_to_file", "res://scenes/maps/caverna_bifurcacao.tscn")


func _on_agua_body_entered(body: Node2D) -> void:
	agua.play()
	anim.play("fade_in_agua")

func esq_ou_dir():
		if lucy.position.x >= 0 :
			health_component.receber_dano(1,-1)
			lucy.global_position = spawn_bd.global_position

		else:
			health_component.receber_dano(1,-1) 
			lucy.global_position = spawn_be.global_position


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "fade_in_agua":
		anim.play("fade_out")


func _on_conexao_2_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		GameManager.spawn_marker = "SpawnEsquerda"
		GameManager.came_from = "conexao1"
		get_tree().call_deferred("change_scene_to_file", "res://scenes/maps/conexao_2.tscn")
