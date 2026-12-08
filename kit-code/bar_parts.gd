extends RefCounted

const ThemeBuilder = preload("res://ui/theme/soulmarked_theme.gd")
const UNIT := ThemeBuilder.UNITS_PER_PT


static func place(control: Control, x: float, y: float, width: float, height: float) -> void:
	control.position = Vector2(x, y)
	control.size = Vector2(maxf(0.0, width), height)


static func place_label(label: Label, x: float, center_y: float, width: float) -> void:
	var height := label.get_minimum_size().y
	place(label, x, floorf(center_y - height * 0.5), width, height)


static func center_label(label: Label, center_x: float, center_y: float) -> void:
	var width := ceilf(label.get_minimum_size().x)
	place_label(label, floorf(center_x - width * 0.5), center_y, width)


static func place_fill(clip: Control, fill: Panel, area: Rect2, fraction: float, end_cap: TextureRect = null) -> void:
	# Полная фактура под неподвижным левым краем.
	fill.size = area.size
	clip.position = area.position
	# Одна точка темы на экране вмещает UNIT единиц Godot. Округляем край
	# до этой сетки, чтобы соседний пиксель выемки не попадал в заливку.
	var width := roundf(area.size.x * fraction / UNIT) * UNIT
	clip.size = Vector2(minf(area.size.x, width), area.size.y)
	clip.visible = clip.size.x > 0.0
	if end_cap == null:
		return
	end_cap.visible = clip.visible and clip.size.x < area.size.x
	var cap_width := 0.0
	if end_cap.visible:
		var art_size := end_cap.texture.get_size()
		var scaled_width := roundf(area.size.y * art_size.x / art_size.y / UNIT) * UNIT
		cap_width = minf(clip.size.x, scaled_width)
	var body_width := clip.size.x - cap_width
	# Вырезаем фактуру под торцом, чтобы через его сколы была видна выемка.
	place(fill.get_parent() as Control, 0, 0, body_width, area.size.y)
	place(end_cap, body_width, 0, cap_width, area.size.y)
