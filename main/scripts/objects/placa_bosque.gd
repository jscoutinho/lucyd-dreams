extends Node2D

@onready var interact: AnimatedSprite2D = $interact
@onready var placa: Label = $Placa
@onready var baixo: AudioStreamPlayer2D = $Baixo

var player_near = false
var interacting = false

func _ready() -> void:
	if GameManager.linguagem == 0:
		placa.text = "Placa"
	elif GameManager.linguagem ==1:
		placa.text = "Board"
	interact.hide()
	placa.hide()

func _process(_delta: float) -> void:
	if player_near and Input.is_action_just_pressed("interact") and !interacting:
		interacting = true
		interact.play("press")
		baixo.play()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Lucy_fora":
		player_near = true
		interact.show()
		interact.play("idle")
		placa.show()


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Lucy_fora":
		player_near = false
		interact.hide()
		placa.hide()
		interacting = false
		


func _on_interact_animation_finished() -> void:
	match interact.animation:
		"press":
			if GameManager.linguagem == 0:
				var dialogue = get_tree().current_scene.get_node("UI/DialogueBox")
				dialogue.show_dialogue(["O caminho a frente leva ao Bosque"], "Placa")
			elif GameManager.linguagem == 1:
				var dialogue = get_tree().current_scene.get_node("UI/DialogueBox")
				dialogue.show_dialogue(["The path ahead leads to the Woods."], "Board")
			interact.play("release")

		"release":
			interact.play("idle")
			interacting = false
