## Мягкая тень кита (замечание владельца W7): под плитой окна и под кнопкой.
## Рисуется позади владельца, поэтому не меняет его размер и раскладку.
extends RefCounted

const Builder := preload("res://ui/theme/soulmarked_theme.gd")


## Панель-тень под плитой: blur — радиус размытия, drop — сдвиг вниз, inset — сколько спрятано под краем плиты.
static func make(blur_pt: float, drop_pt: float, alpha: float, inset_pt := 3.0, radius_pt := 8.0) -> Panel:
	var units := float(Builder.UNITS_PER_PT)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, alpha)
	style.set_corner_radius_all(roundi(radius_pt * units))
	style.set_expand_margin_all(-inset_pt * units)
	style.shadow_color = Color(0, 0, 0, alpha)
	style.shadow_size = roundi((blur_pt + inset_pt) * units)
	style.shadow_offset = Vector2(0, drop_pt * units)
	var shadow := Panel.new()
	shadow.name = "Shadow"
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shadow.add_theme_stylebox_override("panel", style)
	return shadow


## Тень под кнопкой: живёт внутри её плиты и рисуется позади неё.
static func under(surface: Control, blur_pt := 6.0, drop_pt := 4.0, alpha := 0.62, trim_y_pt := 0.0) -> void:
	var shadow := make(blur_pt, drop_pt, alpha)
	shadow.show_behind_parent = true
	surface.add_child(shadow)
	shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# У кнопок окна видимая плита ниже зоны нажатия на невидимое поле сверху и снизу.
	shadow.offset_top = trim_y_pt * Builder.UNITS_PER_PT
	shadow.offset_bottom = -shadow.offset_top
