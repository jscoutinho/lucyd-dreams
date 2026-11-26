extends Node2D

@onready var interact: AnimatedSprite2D = $interact
@onready var guitarra: Label = $Guitarra
@onready var baixo: AudioStreamPlayer2D = $Baixo
@onready var nome: Label = $Guitarra

var player_near = false
var interacting = false

func _ready() -> void:
	if GameManager.linguagem == 0:
		nome.text = "Contrabaixo";
	elif GameManager.linguagem == 1:
		nome.text = "Bass"
	interact.hide()
	guitarra.hide()

func _process(_delta: float) -> void:
	if player_near and Input.is_action_just_pressed("interact") and !interacting:
		interacting = true
		interact.play("press")
		baixo.play()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Lucy":
		player_near = true
		interact.show()
		interact.play("idle")
		guitarra.show()


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Lucy":
		player_near = false
		interact.hide()
		guitarra.hide()
		interacting = false
		


func _on_interact_animation_finished() -> void:
	match interact.animation:
		"press":
			if GameManager.linguagem == 0:
				var dialogue = get_tree().current_scene.get_node("UI/DialogueBox")
				dialogue.show_dialogue(["Eu não deveria ter tocado nele hoje.", "Fazia tanto tempo que ele estava guardado...", "Desde que..."], "Lucy")
			elif GameManager.linguagem == 1:
				var dialogue = get_tree().current_scene.get_node("UI/DialogueBox")
				dialogue.show_dialogue(["I shouldn't have played it today.", "It had been put away for so long...", "Ever since..."], "Lucy")
			interact.play("release")

		"release":
			interact.play("idle")
			interacting = false
