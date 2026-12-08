extends RefCounted
## Полёт значков валюты к счётчику (Св-83, №40): не больше 8 значков, 0,5–0,7 с по дуге.
## Значки живут в `host`, нажатий не ловят и сами себя удаляют. Реакцию плашки (счёт, пульс) даёт сама плашка.

const MAX_ICONS := 8
const MIN_SECONDS := 0.5
const MAX_SECONDS := 0.7


## `from_global` — точка на холсте, откуда летит (центр кнопки «Забрать», сундука). Возвращает число значков.
static func fly(host: Control, texture: Texture2D, from_global: Vector2, target: Control, count: int, side: float) -> int:
	if host == null or texture == null or not is_instance_valid(target) or not target.is_visible_in_tree():
		return 0
	var inverse := host.get_global_transform_with_canvas().affine_inverse()
	var start := inverse * from_global
	var finish := inverse * (target.get_global_transform_with_canvas() * (Vector2(target.size.y, target.size.y) * 0.5))
	var shown := clampi(count, 1, MAX_ICONS)
	for index in shown:
		var icon := TextureRect.new()
		icon.texture = texture
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.size = Vector2.ONE * side
		icon.pivot_offset = icon.size * 0.5
		icon.modulate.a = 0.0
		host.add_child(icon)
		var spread := Vector2.from_angle(TAU * float(index) / shown) * side * 0.9
		var arc := (start + finish) * 0.5 + Vector2(0.0, -side * 4.0) + spread
		var seconds := lerpf(MIN_SECONDS, MAX_SECONDS, float(index) / maxi(1, shown - 1))
		var tween := icon.create_tween()
		tween.tween_interval(0.04 * index)
		tween.tween_property(icon, "modulate:a", 1.0, 0.06)
		tween.parallel().tween_method(func(t: float) -> void:
			icon.position = _bezier(start, arc, finish, t) - icon.size * 0.5
			icon.scale = Vector2.ONE * lerpf(1.0, 0.7, t), 0.0, 1.0, seconds).set_ease(Tween.EASE_IN)
		tween.tween_callback(icon.queue_free)
	return shown


static func _bezier(a: Vector2, b: Vector2, c: Vector2, t: float) -> Vector2:
	return a.lerp(b, t).lerp(b.lerp(c, t), t)
