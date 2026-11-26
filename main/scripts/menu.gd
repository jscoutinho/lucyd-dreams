extends Control
@onready var lucy: AnimatedSprite2D = $"Lucy/Lucy + Title"
@onready var anim: AnimationPlayer = $anim
@onready var select: AudioStreamPlayer = $select
@onready var language: Button = $language
@onready var game_btn: Button = $buttons/game_btn
@onready var quit_btn: Button = $buttons/quit_btn
@onready var label: Label = $madeby/Label

var iniciando_jogo = false


func _ready() -> void:
	MusicManager.tocar_musica(load("res://assets/msc/lucid-dreams.mp3"))

func _process(_delta: float) -> void:
	if GameManager.linguagem == 0:
		game_btn.text = "   Novo Jogo   "
		quit_btn.text = "   Sair   "
		language.text = "pt-br"
		label.text = "Feito por"
	elif GameManager.linguagem == 1:
		game_btn.text = "   New Game   "
		quit_btn.text = "   Quit   "
		language.text = "en"
		label.text = "Made By"


func _on_game_btn_pressed() -> void:
	
	if iniciando_jogo:
		return

	iniciando_jogo = true
	select.play()

	lucy.play("dormindo")   
	anim.play("fade_out")
	



func _on_quit_btn_pressed() -> void:
	select.play()
	lucy.play("quit")
	anim.play("fade_out")


func _on_js_coutinho_pressed() -> void:
	OS.shell_open("https://github.com/jscoutinho")


func _on_lucy__title_animation_finished() -> void:
	if lucy.animation == "dormindo":

		get_tree().change_scene_to_file("res://scenes/maps/intro.tscn")
	if lucy.animation == "quit":
		get_tree().quit()


func _on_language_pressed() -> void:
	if GameManager.linguagem == 0:
		GameManager.linguagem = 1
	elif GameManager.linguagem == 1:
		GameManager.linguagem = 0
