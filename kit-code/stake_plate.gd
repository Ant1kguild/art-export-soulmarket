extends PanelContainer

const Locale := preload("res://core/locale.gd")
const REFERENCE_HEIGHT := 114.0
const REFERENCE_FIELDS := Vector4(45, 19, 38, 26)
const CAP_RATIO := 0.714

var _locale := "ru"
var _language_explicit := false
var _victory: Dictionary = {}
var _defeat: Dictionary = {}

@onready var _victory_label: Label = $Lines/Victory
@onready var _defeat_label: Label = $Lines/Defeat


func _enter_tree() -> void:
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _locale != active:
			_locale = active
			if is_node_ready():
				_refresh()


func _exit_tree() -> void:
	Locale.unbind_language(self, _on_language_changed)


func _on_language_changed(code: String) -> void:
	_locale = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_refresh()


func _active_language() -> String:
	return _locale if _language_explicit else Locale.get_language()


func _ready() -> void:
	minimum_size_changed.connect(_fit_height)
	_refresh()


func set_stake(victory: Dictionary, defeat: Dictionary) -> void:
	_victory = victory.duplicate()
	_defeat = defeat.duplicate()
	if is_node_ready():
		_refresh()


func set_language(locale: String) -> void:
	_locale = "en" if locale.to_lower() == "en" else "ru"
	_language_explicit = true
	if is_node_ready():
		_refresh()


func _refresh() -> void:
	_locale = _active_language()
	_victory_label.language = _locale
	_defeat_label.language = _locale
	_victory_label.text = _victory.get(_locale, "")
	_defeat_label.text = _defeat.get(_locale, "")
	_fit_lines()


func _fit_lines() -> void:
	var height := get_theme_constant("frame_height")
	var fields := REFERENCE_FIELDS * height / REFERENCE_HEIGHT
	var victory_font := _victory_label.get_theme_font("font")
	var victory_size := _victory_label.get_theme_font_size("font_size")
	var defeat_font := _defeat_label.get_theme_font("font")
	var defeat_size := _defeat_label.get_theme_font_size("font_size")
	var plate := theme.get_stylebox("panel", &"StakePlate").duplicate() as StyleBoxTexture
	# Поля эталона сняты до глифов. Часть поля уже входит в метрики строки.
	plate.content_margin_left = roundf(fields.x)
	plate.content_margin_top = roundf(maxf(0, fields.y - victory_font.get_ascent(victory_size) + victory_size * CAP_RATIO))
	plate.content_margin_right = roundf(fields.z)
	plate.content_margin_bottom = roundf(maxf(0, fields.w - defeat_font.get_descent(defeat_size)))
	add_theme_stylebox_override("panel", plate)
	var line_width := maxf(
		victory_font.get_multiline_string_size(_victory_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, victory_size).x,
		defeat_font.get_multiline_string_size(_defeat_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, defeat_size).x)
	var width := minf(get_theme_constant("frame_width"), ceilf(line_width + plate.get_minimum_size().x))
	custom_minimum_size = Vector2(width, height)
	if not get_parent() is Container:
		var right := position.x + size.x
		size.x = width
		position.x = right - size.x


func _fit_height() -> void:
	if not get_parent() is Container:
		size.y = get_combined_minimum_size().y
