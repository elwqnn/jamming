class_name BallType
extends Resource

@export var texture: Texture2D
@export_range(0, 99) var max_shots: int = 4
@export var max_generations: int = 0
@export var drain: Array[BumperAction] = []
