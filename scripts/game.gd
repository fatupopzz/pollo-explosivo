extends Node2D

var clicks = 0
var pollo_vivo = true
var high_score = 0

const PROBABILIDAD_EXPLOSION = 5
const RUTA_SAVE = "user://highscore.save"

@onready var pollo_sprite = $Pollo
@onready var clicks_label = $UI/ClicksLabel
@onready var highscore_label = $UI/HighScoreLabel
@onready var mensaje_label = $UI/MensajeLabel
@onready var sonido_explosion = $SonidoExplosion
@onready var sonido_click = $SonidoClick
@onready var musica_fondo = $MusicaFondo

func _ready():
	high_score = cargar_high_score()
	actualizar_ui()
	mensaje_label.visible = false
	
	# Inicia la animación de parpadeo
	pollo_sprite.play("idle")
	
	# Inicia la música de fondo
	if musica_fondo:
		musica_fondo.play()

func _on_pollo_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		manejar_click()

func manejar_click():
	if not pollo_vivo:
		reiniciar_juego()
		return
	
	var numero_suerte = randi() % 100
	
	if numero_suerte < PROBABILIDAD_EXPLOSION:
		explotar()
	else:
		clicks += 1
		actualizar_ui()
		feedback_visual()

func explotar():
	pollo_vivo = false
	
	# Detiene la animación y cambia a sprite de explosión
	pollo_sprite.stop()
	pollo_sprite.animation = "explosion"
	pollo_sprite.frame = 0
	
	sonido_explosion.play()
	
	mensaje_label.text = "BOOM!\nJAJA MALOOO INTENTALO OTRA VEZ"
	mensaje_label.visible = true
	
	if clicks > high_score:
		high_score = clicks
		guardar_high_score(high_score)
		mensaje_label.text += "\n MAMITA RICA TE XUPO TOOL ANFIBIO"
	
	actualizar_ui()

func reiniciar_juego():
	clicks = 0
	pollo_vivo = true
	
	# Vuelve a la animación de parpadeo
	pollo_sprite.play("idle")
	
	mensaje_label.visible = false
	actualizar_ui()

func feedback_visual():
	if sonido_click:
		sonido_click.play()
	var rotacion = randf_range(-10, 10)
	var tween = create_tween()
	tween.tween_property(pollo_sprite, "rotation_degrees", rotacion, 0.08)
	tween.tween_property(pollo_sprite, "rotation_degrees", 0, 0.08)

func actualizar_ui():
	clicks_label.text = "Clicks: " + str(clicks)
	highscore_label.text = "High Score: " + str(high_score)

func cargar_high_score() -> int:
	if FileAccess.file_exists(RUTA_SAVE):
		var file = FileAccess.open(RUTA_SAVE, FileAccess.READ)
		var score = file.get_32()
		file.close()
		return score
	return 0

func guardar_high_score(score: int):
	var file = FileAccess.open(RUTA_SAVE, FileAccess.WRITE)
	file.store_32(score)
	file.close()
