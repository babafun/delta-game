extends Control

# Parallelogram straddles the top edge of the dialogue panel.
# Vertical midpoint sits at y=0. Width fits the character name.
const SKEW: float = 14.0
const H_PAD: float = 16.0
const V_PAD: float = 6.0

var _style: DialogueStyle
var _pending_style: DialogueStyle
@onready var _label: Label = $Label


func set_style(style: DialogueStyle) -> void:
	if not is_node_ready():
		_pending_style = style
		return
	_apply_style(style)


func _ready() -> void:
	_label.resized.connect(_on_label_resized)
	if _pending_style != null:
		_apply_style(_pending_style)
		_pending_style = null


func _apply_style(style: DialogueStyle) -> void:
	_style = style
	_label.text = style.character_name
	# Name text uses bg colour 2 so it reads against the parallelogram fill.
	_label.add_theme_color_override("font_color", style.background_colour_2)
	_label.add_theme_font_size_override("font_size", 18)
	_resize_to_label()
	queue_redraw()


func _on_label_resized() -> void:
	_resize_to_label()
	queue_redraw()


func _resize_to_label() -> void:
	var label_size := _label.get_minimum_size()
	var total_w := label_size.x + H_PAD * 2.0 + SKEW
	var total_h := label_size.y + V_PAD * 2.0
	custom_minimum_size = Vector2(total_w, total_h)
	size = custom_minimum_size
	position.y = -total_h * 0.5
	_label.position = Vector2(H_PAD + SKEW * 0.5, V_PAD)


func _draw() -> void:
	if _style == null:
		return

	var w := size.x
	var h := size.y
	var points := PackedVector2Array([
		Vector2(SKEW, 0.0),
		Vector2(w, 0.0),
		Vector2(w - SKEW, h),
		Vector2(0.0, h),
	])
	draw_colored_polygon(points, _style.text_colour)
