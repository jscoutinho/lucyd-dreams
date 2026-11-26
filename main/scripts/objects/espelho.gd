extends Node2D

@onready var interact: AnimatedSprite2D = $interact
@onready var nome: Label = $CalendarioN
@onready var pegando: AudioStreamPlayer2D = $pegando

var player_near = false
var interacting = false

func _ready() -> void:
	if GameManager.linguagem == 0:
		nome.text = "Espelho"
	elif GameManager.linguagem == 1:
		nome.text = "Mirror"
	interact.hide()
	nome.hide()

func _process(_delta: float) -> void:
	if player_near and Input.is_action_just_pressed("interact") and !interacting:
		interacting = true
		interact.play("press")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Lucy":
		player_near = true
		interact.show()
		interact.play("idle")
		nome.show()


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Lucy":
		player_near = false
		interact.hide()
		nome.hide()
		interacting = false
		


func _on_interact_animation_finished() -> void:
	match interact.animation:
		"press":
			pegando.play()
			if GameManager.linguagem == 0:
				var dialogue = get_tree().current_scene.get_node("UI/ImageBox")
				dialogue.show_dialogue(["Pílulas Demais..." ], "Lucy", "res://assets/jogo/casa/banheiro/espelho-banheiro.png")
			elif GameManager.linguagem == 1:
				var dialogue = get_tree().current_scene.get_node("UI/ImageBox")
				dialogue.show_dialogue(["So many pills..." ], "Lucy", "res://assets/jogo/casa/banheiro/espelho-banheiro.png")
			interact.play("release")

		"release":
			interact.play("idle")
			interacting = false
