
extends TextureButton

var menu_select: AudioStreamPlayer

@export_group("Zoom")
@export var hover_scale: float = 1.08
@export var animation_duration: float = 0.19

@export_group("Shake")
@export var shake_strength: float = 1.5
@export var shake_speed: float = 18.0
@export var rotation_strength: float = 1.5

var tween: Tween
var hovering := false
var time := 0.0

var original_position: Vector2
var original_rotation: float


func _ready():
	pivot_offset = size / 2

	original_position = position
	original_rotation = rotation

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

	menu_select = AudioStreamPlayer.new()
	menu_select.stream = preload("res://res/SFX/menu_select.wav")
	add_child(menu_select)


func _on_mouse_entered():
	hovering = true

	animate_scale(Vector2.ONE * hover_scale)
	menu_select.play()


func _on_mouse_exited():
	hovering = false

	animate_scale(Vector2.ONE)


func animate_scale(target: Vector2):
	if tween and tween.is_running():
		tween.kill()

	tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		self,
		"scale",
		target,
		animation_duration
	)


func _process(delta):
	time += delta

	var target_offset := Vector2.ZERO
	var target_rotation := original_rotation

	if hovering:
		target_offset.x = sin(time * shake_speed) * shake_strength
		target_offset.y = cos(time * shake_speed * 0.7) * shake_strength * 0.5

		target_rotation += sin(time * shake_speed * 0.5) * deg_to_rad(rotation_strength)

	position = position.lerp(
		original_position + target_offset,
		1.0 - exp(-10.0 * delta)
	)

	rotation = lerp_angle(
		rotation,
		target_rotation,
		1.0 - exp(-10.0 * delta)
	)
