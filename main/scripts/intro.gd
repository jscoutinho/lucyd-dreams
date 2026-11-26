extends Control

var slides = []

var slide_atual = 0

func mostrar_slide():
	$img.texture = slides[slide_atual]["imagem"]

	$Label.text = slides[slide_atual]["texto"]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	if GameManager.linguagem == 0:
		slides = [
	{
		"imagem": preload("res://assets/intro/img-1.png"),
		"texto": "Eu não deveria ter feito uma coisa tão estúpida assim. Eu sei do que eu sou capaz, e isso estava além da minha capacidade"
	},
	{
		"imagem": preload("res://assets/intro/img-2.png"),
		"texto": "Eu só queria sentir de novo o que eu senti naquele dia. Mas não tem como trazer aquele momento de volta"
	},
	{
		"imagem": preload("res://assets/intro/img-3.png"),
		"texto": "Ela me deu tanta coisa, eu deveria ter agradecido mais, feito mais. Ou pelo menos ter acertado a parte favorita dela"
	},
	{
		"imagem": preload("res://assets/intro/img-4.png"),
		"texto": "Eu nunca vou ser tão talentosa, alegre, especial e incrível como você foi. Me desculpe, eu falhei"
	}
]
	elif GameManager.linguagem == 1:
		slides = [
			{
			"imagem": preload("res://assets/intro/img-1.png"),
			"texto": "I shouldn't have done something so stupid. I know what I'm capable of, and this was beyond my ability."
		},
		{
			"imagem": preload("res://assets/intro/img-2.png"),
			"texto": "I just wanted to feel again what I felt that day. But there's no way to bring that moment back."
		},
		{
			"imagem": preload("res://assets/intro/img-3.png"),
			"texto": "She gave me so much, I should have thanked her more, done more. Or at least hit her favorite part."
		},
		{
			"imagem": preload("res://assets/intro/img-4.png"),
			"texto": "I will never be as talented, joyful, special, and amazing as you were. I'm sorry, I failed."
		}

		]
	
	mostrar_slide()
	MusicManager.tocar_musica(load("res://assets/msc/Morte.mp3"), -15)
	$AnimationPlayer.play("fade_in")

func _input(event):

	if event.is_action_pressed("ui_accept"):

		$AnimationPlayer.play("fade_out")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "fade_out":

		slide_atual += 1

		if slide_atual >= slides.size():

			get_tree().change_scene_to_file("res://scenes/maps/casa.tscn")
			return

		mostrar_slide()

		$AnimationPlayer.play("fade_in")
