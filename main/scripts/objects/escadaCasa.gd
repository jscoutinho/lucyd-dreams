extends Node2D

@onready var interact: AnimatedSprite2D = $interact
@onready var escadan: Label = $EscadaN

var player_near = false
var interacting = false

func _ready() -> void:
	if GameManager.linguagem == 0:
		escadan.text = "Esacada"
	elif GameManager.linguagem == 1:
		escadan.text = "Stairs"
	interact.hide()
	escadan.hide()

func _process(_delta: float) -> void:
	if player_near and Input.is_action_just_pressed("interact") and !interacting:
		interacting = true
		interact.play("press")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Lucy":
		player_near = true
		interact.show()
		interact.play("idle")
		escadan.show()


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Lucy":
		player_near = false
		interact.hide()
		escadan.hide()
		interacting = false
		


func _on_interact_animation_finished() -> void:
	match interact.animation:
		"press":
			if GameManager.linguagem == 0:
				var dialogue = get_tree().current_scene.get_node("UI/DialogueBox")
				dialogue.show_dialogue(["Não deveria incomodar ele a essa hora."], "Lucy")
			elif GameManager.linguagem == 1:
				var dialogue = get_tree().current_scene.get_node("UI/DialogueBox")
				dialogue.show_dialogue(["I shouldn't bother him at this hour."], "Lucy")
			interact.play("release")

		"release":
			interact.play("idle")
			interacting = false
