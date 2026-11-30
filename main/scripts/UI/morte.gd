extends Node2D
@onready var anim_sprite: AnimatedSprite2D = $CanvasLayer/Control/Despertador
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var select: AudioStreamPlayer = $AudioStreamPlayer


@onready var titulo: Label = $CanvasLayer/Título
@onready var voltar_btn: Button = $CanvasLayer/Voltar
@onready var sair_para_o_menu: Button = $"CanvasLayer/Sair para o Menu"


func play_desp():
	anim_player.play("fade_out_desp")

var voltar = -1

func _ready() -> void:
	if GameManager.linguagem == 0:
		titulo.text = "Parece que você teve outro pesadelo..."
		voltar_btn.text = "Mais 5 minutos"
		sair_para_o_menu.text = "Levantar"
	elif GameManager.linguagem == 1:
		titulo.text = "Looks like you had another nightmare..."
		voltar_btn.text = "5 More Minutes"
		sair_para_o_menu.text = "Get Up"
	GameManager.vida_lucy = 4


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func escolha():
	if voltar == 0:
		get_tree().change_scene_to_file("res://scenes/maps/caverna_bifurcacao.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/maps/menu.tscn")

func _on_voltar_pressed() -> void:
	anim_sprite.play("voltar")
	voltar = 0;
	select.play()
	anim_player.play("fade_out")
	
	GameManager.spawn_position = Vector2.ZERO;
	GameManager.came_from = "";
	GameManager.spawn_marker = "";
	GameManager.tutorial1 = false;

	GameManager.vida_lucy = 4;
	GameManager.vida_maxima_lucy = 4;

	GameManager.medoaltura = 0;
	GameManager.poderes = 0;

	GameManager.has_key = false;
	
	
	

func _on_sair_para_o_menu_pressed() -> void:
	anim_sprite.play("sair")
	anim_player.play("fade_out")
	select.play()
