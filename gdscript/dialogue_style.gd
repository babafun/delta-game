# dialogue_style.gd
class_name DialogueStyle
extends Resource

enum Motif {
	SQUARES,
	TRIANGLES
}

@export var character_name: String
@export var background_colour: Color
@export var background_colour_2: Color
@export var text_colour: Color
@export var motif_colour: Color
@export var motif_type: Motif = Motif.SQUARES

@export var motif_count: int = 20
@export var motif_size: float = 18.0
@export var motif_speed: float = 0.3
@export var motif_opacity: float = 0.25
