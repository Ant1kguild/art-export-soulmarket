## Единственная кнопка закрытия кита: «×» в медальоне, центр знака по чернилам, размер постоянный.
## Окна, баннер заголовка и листы берут её, а не собирают свою (решение владельца 30.11.2026).
extends Button

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const Ink := preload("res://ui/kit/kit_ink.gd")
const Locale := preload("res://core/locale.gd")
const STATES := [&"normal", &"hover", &"pressed", &"disabled", &"focus"]
## Видимый медальон 36 pt внутри зоны касания 48 pt; «×» занимает половину медальона.
const MEDALLION_PT := 36.0
const GLYPH_RATIO := 0.5

@export var glyph_texture: Texture2D
@export var label_key := "kit.close_button.close"

var _locale := "ru"
var _language_explicit := false

var _shown_state: StringName = &""

@onready var _glyph: TextureRect = $Glyph


func _enter_tree() -> void:
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _locale != active:
			_locale = active
			if is_node_ready():
				_apply_copy()


func _exit_tree() -> void:
	Locale.unbind_language(self, _on_language_changed)


func _on_language_changed(code: String) -> void:
	_locale = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	_apply_copy()


func _active_language() -> String:
	return _locale if _language_explicit else Locale.get_language()


func _ready() -> void:
	var touch := float(get_theme_constant("touch_target", Builder.TOKEN_TYPE))
	custom_minimum_size = Vector2.ONE * touch
	size = custom_minimum_size
	# Кнопка не меняет размер от подписи и не принимает фокус при открытии окна сама.
	text = ""
	icon = null
	clip_text = true
	_glyph.texture = glyph_texture if glyph_texture != null else get_theme_icon("icon", &"WindowClose")
	# Button с 4.3 рисует значок темы сам; знак рисует только Glyph по центру чернил.
	var blank := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	add_theme_icon_override("icon", ImageTexture.create_from_image(blank))
	for event: Signal in [button_down, button_up, mouse_entered, mouse_exited, focus_entered, focus_exited]:
		event.connect(_layout_glyph, CONNECT_DEFERRED)
	resized.connect(_layout_glyph)
	_apply_copy()
	if not _shown_state.is_empty():
		_apply_shown_state()
	_layout_glyph()


## Недоступность меняется без сигнала кнопки: чернила знака сверяются при каждой перерисовке.
func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAW and _glyph != null:
		var ink := get_theme_color("text_disabled", Builder.TOKEN_TYPE) if disabled else Color.WHITE
		if _glyph.self_modulate != ink:
			_glyph.self_modulate = ink


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


## Показ состояния на листах кита без настоящего указателя.
func set_state(value: StringName) -> bool:
	if value not in STATES:
		return false
	_shown_state = value
	if is_node_ready():
		_apply_shown_state()
	return true


## Стили темы доступны только в дереве, поэтому показ состояния применяется в _ready.
func _apply_shown_state() -> void:
	var value := _shown_state
	disabled = value == &"disabled"
	for slot: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		remove_theme_stylebox_override(slot)
	if value in [&"hover", &"pressed"]:
		add_theme_stylebox_override(&"normal", get_theme_stylebox(value))
	var edge := get_node_or_null("FocusEdge") as Panel
	if edge != null:
		# Лист кита показывает кромку фокуса без захвата фокуса страницы.
		edge.add_theme_stylebox_override(&"panel", get_theme_stylebox(&"focus"))
		edge.visible = value == &"focus"
	_layout_glyph()


## Другой знак в том же медальоне: «←» у вложенных окон, значок соседнего экрана у вкладки (Св-77).
func set_glyph(texture: Texture2D) -> void:
	glyph_texture = texture
	if _glyph != null:
		_glyph.texture = texture
		_layout_glyph()


func set_locale(code: String) -> void:
	_locale = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = true
	_apply_copy()


func _get_minimum_size() -> Vector2:
	return Vector2.ONE * float(get_theme_constant("touch_target", Builder.TOKEN_TYPE))


func _apply_copy() -> void:
	_locale = _active_language()
	accessibility_name = Locale.tr_for(_locale, label_key)


func _layout_glyph() -> void:
	if _glyph == null:
		return
	var units := float(Builder.UNITS_PER_PT)
	var down := _shown_state == &"pressed" or get_draw_mode() in [DRAW_PRESSED, DRAW_HOVER_PRESSED]
	var side := roundf(MEDALLION_PT * GLYPH_RATIO * units)
	var origin := ((size - Vector2.ONE * side) * 0.5).floor()
	if down:
		origin.y += Builder.PRESS_SHIFT_PT * units
	Ink.place_centered(_glyph, Rect2(origin, Vector2.ONE * side))
	_glyph.self_modulate = get_theme_color("text_disabled", Builder.TOKEN_TYPE) if disabled else Color.WHITE

