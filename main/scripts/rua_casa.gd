extends Node2D
@onready var sino: AudioStreamPlayer = $AudioStreamPlayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_altura_body_entered(body: Node2D) -> void:
	if GameManager.medoaltura == 0 :
		sino.play()
		if GameManager.linguagem == 0:
			var dialogue = get_tree().current_scene.get_node("UI/DialogueBox")
			dialogue.show_dialogue(["Parece que o som vem do outro lado do abismo...", "Acho que é um bom dia para superar o medo de altura."], "Lucy")
		elif GameManager.linguagem == 1:
			var dialogue = get_tree().current_scene.get_node("UI/DialogueBox")
			dialogue.show_dialogue(["Seems like the sound is coming from the other side of the abyss...", "I guess today is a good day to overcome my fear of heights."], "Lucy")	
		GameManager.medoaltura = 1; 
