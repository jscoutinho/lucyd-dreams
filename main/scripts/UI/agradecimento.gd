extends Control
@onready var select: AudioStreamPlayer = $select

@onready var responda: Label = $Responda
@onready var um: Label = $"1"
@onready var dois: Label = $"2"
@onready var tres: Label = $"3"
@onready var quatro: Label = $"4"
@onready var button: Button = $Button
@onready var pesquisa: Button = $Pesquisa



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if GameManager.linguagem == 0:
		button.text = "Voltar para o menu"
		pesquisa.text = "Ir para a pesquisa"
		responda.text = "Responda nossa pesquisa de feedback!"
		um.text = "Você chegou ao final da Pré-Alfa."
		dois.text = "Mas antes de dizer adeus preciso falar algumas coisas"
		tres.text = "Quero agradecer a você. Sim você que acreditou nesse jogo e entrou para jogar."
		quatro.text = "Também aos meus amigos e minha comunidade. Nada disso seria possível sem vocês!
Nos vemos na continuação da Aventura da Lucille."
	elif GameManager.linguagem == 1:
		button.text = "Return to Main Menu"
		pesquisa.text = "Go to Survey"
		responda.text = "Answer our feedback survey!"
		um.text = "You've reached the end of the Pre-Alpha."
		dois.text = "But before saying goodbye, I have a few things to say."
		tres.text = "I want to thank you. Yes, you, who believed in this game and took the time to play it."
		quatro.text = "I'd also like to thank my friends and my community. None of this would have been possible without you!See you in the continuation of Lucille's Adventure."
		
	MusicManager.tocar_musica(load("res://assets/msc/Morte.mp3"), -15)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	select.play()
	GameManager.spawn_position = Vector2.ZERO;
	GameManager.came_from = "";
	GameManager.spawn_marker = "";
	GameManager.tutorial1 = false;

	GameManager.vida_lucy = 4;
	GameManager.vida_maxima_lucy = 4;

	GameManager.medoaltura = 0;
	GameManager.poderes = 0;

	GameManager.has_key = false;
	
	get_tree().call_deferred("change_scene_to_file",("res://scenes/maps/menu.tscn"))


func _on_pesquisa_pressed() -> void:
	select.play()
	OS.shell_open("https://docs.google.com/forms/d/e/1FAIpQLSeHQd_6I8meoWXNFGmvUZpBbCjIlQa_ZoWHnLJu-tD6rRaWgA/viewform?usp=dialog")
