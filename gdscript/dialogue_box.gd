extends CanvasLayer

@onready var background: Panel           = $Background
@onready var clip: SubViewportContainer  = $Background/Clip
@onready var viewport: SubViewport       = $Background/Clip/SubViewport
@onready var gradient_bg: Control        = $Background/Clip/SubViewport/Layers/GradientBg
@onready var name_tag: Control           = $Background/NameTag
@onready var dialogue_text: RichTextLabel = $Background/Clip/SubViewport/Layers/Content/VBox/DialogueText
@onready var motif_layer: Control        = $Background/Clip/SubViewport/Layers/MotifLayer

var current_style: DialogueStyle


func _ready() -> void:
	background.resized.connect(_sync_viewport_size)
	_sync_viewport_size()
	var suture_style: DialogueStyle = load(
		"res://assets/dialogue/suture_style.tres"
	) as DialogueStyle
	set_character(suture_style)


func _sync_viewport_size() -> void:
	var s: Vector2 = background.size
	viewport.size = Vector2i(int(s.x), int(s.y))
	clip.get_material().set_shader_parameter("size", s)


func set_character(style: DialogueStyle) -> void:
	if style == null:
		return
	current_style = style
	gradient_bg.set_colours(style.background_colour, style.background_colour_2)
	dialogue_text.add_theme_color_override("default_color", style.text_colour)
	name_tag.set_style(style)
	motif_layer.set_style(style)
