extends TextureRect

@export var direction_textures : Array[Texture] = []

func match_direction(direction : Vector2) -> void:
	match(direction):
		Vector2.RIGHT:
			texture = direction_textures[0]
		Vector2.DOWN:
			texture = direction_textures[1]
		Vector2.LEFT:
			texture = direction_textures[2]
		Vector2.UP:
			texture = direction_textures[3]
