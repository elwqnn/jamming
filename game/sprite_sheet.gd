class_name SpriteSheet
extends RefCounted


## Splits a horizontal strip of square frames and scales one frame to `size` pixels.
static func fit(sprite: Sprite2D, texture: Texture2D, size: float) -> void:
	var frame_size: int = texture.get_height()

	sprite.texture = texture
	sprite.hframes = texture.get_width() / frame_size
	sprite.scale = Vector2.ONE * size / frame_size
