extends Control
@onready var select: AudioStreamPlayer = $select


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	MusicManager.tocar_musica(load("res://assets/msc/Morte.mp3"), -15)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	select.play()
	GameManager.has_key = false
	get_tree().call_deferred("change_scene_to_file",("res://scenes/maps/menu.tscn"))


func _on_pesquisa_pressed() -> void:
	select.play()
	OS.shell_open("https://docs.google.com/forms/d/e/1FAIpQLSeHQd_6I8meoWXNFGmvUZpBbCjIlQa_ZoWHnLJu-tD6rRaWgA/viewform?usp=dialog")
