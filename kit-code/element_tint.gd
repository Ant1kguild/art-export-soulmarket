extends RefCounted
## Цвет и глиф стихии удара касания (F22, GDD 01 Э-6): огонь и лёд; обычный удар без окраски.

const COLORS := {
	"fire": Color("#D06010"),
	"ice": Color("#80B0D0"),
}
const GLYPHS := {
	"fire": preload("res://assets/ui/icons/element_fire_2x.png"),
	"ice": preload("res://assets/ui/icons/element_ice_2x.png"),
}
## Число при совпадении со слабостью крупнее на 25 %.
const NUMBER_SCALE := 1.25
const GLYPH_PT := 14.0


static func is_tinted(element: String) -> bool:
	return COLORS.has(element)


static func color_for(element: String, fallback := Color.WHITE) -> Color:
	return COLORS.get(element, fallback)


## Окрашивает летящее число и ставит глиф стихии справа от него; обычный удар сбрасывает окраску.
static func style_number(number: Control, element: String, units: float) -> void:
	var value := number.get_node("Row/Value") as Label
	var glyph := value.get_node_or_null("ElementGlyph") as TextureRect
	if not is_tinted(element):
		value.remove_theme_color_override("font_color")
		if glyph != null:
			glyph.hide()
		return
	value.add_theme_color_override("font_color", color_for(element))
	if glyph == null:
		glyph = TextureRect.new()
		glyph.name = "ElementGlyph"
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glyph.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glyph.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		value.add_child(glyph)
	glyph.texture = GLYPHS[element]
	var side := GLYPH_PT * units
	var extent := value.get_combined_minimum_size()
	glyph.size = Vector2.ONE * side
	glyph.position = Vector2(extent.x + 2.0 * units, (extent.y - side) * 0.5).round()
	glyph.show()
