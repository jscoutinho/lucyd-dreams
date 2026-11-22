extends CharacterBody2D
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var harpa: AudioStreamPlayer2D = $Harpa

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Lucy_fora" and GameManager.poderes == 0:
		anim.play("atencao")
		harpa.play()
		var dialogue = get_tree().current_scene.get_node("UI/DialogueBox")
		
		var conversa = [
		{
			"sujeito": "???",
			"texto": "Nem mais um passo..."
		},
		{
			"sujeito": "???",
			"texto": "Esses passos... Essa reverberação... Esse barulho..."
		},
		{
			"sujeito": "???",
			"texto": "Você me é familiar... Por acaso você retornou, amiga?"
		},
		{
			"sujeito": "Lucy",
			"texto": "Senhora, eu não sei de quem..."
		},
		{
			"sujeito": "Ella",
			"texto": "Senhora não! Eu me chamo Ella, e eu não reconheço sua voz."
		},
		{
			"sujeito": "Ella",
			"texto": "É a primeira vez que nos falamos?"
		},
		{
			"sujeito": "Lucy",
			"texto": "Acho que sim. Prazer, meu nome é Lucy."
		},
		{
			"sujeito": "Ella",
			"texto": "Espere... Lucy como Lucille do King?"
		},
				{
			"sujeito": "Lucy",
			"texto": "Sim..? Como você sabe disso? Alguém por acaso te contou?"
		},
				{
			"sujeito": "Ella",
			"texto": "O meu Deus! É você mesma! Ela falou tanto de você."
		},
				{
			"sujeito": "Ella",
			"texto": "Eu esperava que fosse mais nova, ou talvez eu tenha ficado mais velha."
		},
				{
			"sujeito": "Lucy",
			"texto": "O Luthier me mandou falar com você sobre uma baixista que andou por aqui."
		},
				{
			"sujeito": "Ella",
			"texto": "Sim, sim! Ela disse que você viria algum dia."
		},
						{
			"sujeito": "Lucy",
			"texto": "E quem era ela? O que mais ela falou?"
		},
						{
			"sujeito": "Ella",
			"texto": "Ela apenas disse que se quisesse ir para onde ela foi precisaria de mais conhecimento."
		},
						{
			"sujeito": "Lucy",
			"texto": "Como exatamente?"
		},
						{
			"sujeito": "Ella",
			"texto": "Três partituras... Ela mesma as fez. Mas ele as escondeu e guardou. O caminho a frente a levará a primeira."
		},
						{
			"sujeito": "Lucy",
			"texto": "Ele?"
		},
						{
			"sujeito": "Ella",
			"texto": "Sim, você vai entender quando ver. Mas por enquanto saiba que pode focar sua música (A) para se curar."
		},
						{
			"sujeito": "Ella",
			"texto": "Boa sorte na sua jornada, Pequena."
		},
		]
		dialogue.show_conversation(conversa)
		MusicManager.tocar_musica(load("res://assets/msc/ella.mp3"))
		
		GameManager.poderes = 1; 



func _on_animated_sprite_2d_animation_finished() -> void:
	if anim.animation == "atencao":
		anim.play("idle")
