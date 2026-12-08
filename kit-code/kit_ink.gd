## Общие приёмы кита: центр значка по «чернилам» и запасная текстура для ещё не нарисованного арта.
extends RefCounted

const MAX_SHIFT := 0.12
static var _centroids: Dictionary = {}


## Сдвиг значка в долях его размера, чтобы центр масс непрозрачных пикселей совпал с центром места.
## Кристалл тяжелее внизу (центр масс на 7 px из 128 ниже середины) и без поправки висит в гнезде низко.
static func ink_shift(texture: Texture2D) -> Vector2:
	if texture == null:
		return Vector2.ZERO
	var key := _key(texture)
	if _centroids.has(key):
		return _centroids[key]
	var shift := Vector2.ZERO
	var image := _image(texture)
	if image != null and not image.is_empty() and not image.is_compressed():
		var size := image.get_size()
		var step := maxi(1, mini(size.x, size.y) / 64)
		var total := 0.0
		var sum := Vector2.ZERO
		for y in range(0, size.y, step):
			for x in range(0, size.x, step):
				var alpha := image.get_pixel(x, y).a
				if alpha > 0.0:
					total += alpha
					sum += Vector2(x + 0.5 * step, y + 0.5 * step) * alpha
		if total > 0.0:
			var centroid := sum / total
			shift = ((Vector2(size) * 0.5 - centroid) / Vector2(size)).clamp(-Vector2.ONE * MAX_SHIFT, Vector2.ONE * MAX_SHIFT)
	_centroids[key] = shift
	return shift


## Ставит TextureRect в квадрат slot внутри родителя: по центру места и со сдвигом по чернилам.
static func place_centered(rect: TextureRect, slot: Rect2, flip_h: bool = false) -> void:
	var shift := ink_shift(rect.texture)
	if flip_h:
		shift.x = -shift.x
	rect.position = (slot.position + shift * slot.size).round()
	rect.size = slot.size


## Текстура по согласованному пути, а пока её нет — запасная, чтобы проект грузился до прихода арта.
static func texture_or(path: String, fallback: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return load(fallback) as Texture2D


static func _key(texture: Texture2D) -> String:
	if texture is AtlasTexture:
		var atlas := texture as AtlasTexture
		return "%s|%s" % [_key(atlas.atlas), atlas.region]
	return texture.resource_path if not texture.resource_path.is_empty() else str(texture.get_instance_id())


static func _image(texture: Texture2D) -> Image:
	if texture is AtlasTexture:
		var atlas := texture as AtlasTexture
		var source := _image(atlas.atlas)
		if source == null:
			return null
		return source.get_region(Rect2i(atlas.region))
	var image := texture.get_image()
	if image != null and image.is_compressed():
		image.decompress()
	return image
