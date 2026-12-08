extends PanelContainer

const Locale = preload("res://core/locale.gd")
const SIZE_PT := Vector2(222, 40)
const EXAMPLE_KEY := "kit.chat_line.guild_example"

var _locale := "ru"
var _language_explicit := false
var _has_message := false


func _enter_tree() -> void:
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _locale != active:
			_locale = active
			if is_node_ready():
				_apply_language(_locale)


func _exit_tree() -> void:
	Locale.unbind_language(self, _on_language_changed)


func _on_language_changed(code: String) -> void:
	_locale = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_apply_language(_locale)


func _active_language() -> String:
	return _locale if _language_explicit else Locale.get_language()


func _ready() -> void:
	custom_minimum_size = SIZE_PT * get_theme_constant("units_per_pt", &"KitTokens")
	_apply_language(_active_language())


func set_language(locale: String) -> void:
	_locale = "en" if locale.to_lower() == "en" else "ru"
	_language_explicit = true
	_apply_language(_locale)


func _apply_language(locale: String) -> void:
	_locale = locale
	var label: Label = $Message
	label.language = locale
	if not _has_message:
		label.text = Locale.tr_for(locale, EXAMPLE_KEY)
	accessibility_name = label.text


func set_message(text: String) -> void:
	_has_message = true
	$Message.text = text
	accessibility_name = text


func content_width_pt() -> float:
	var label: Label = $Message
	var line := TextLine.new()
	line.add_string(label.text, label.get_theme_font("font"), label.get_theme_font_size("font_size"), label.language)
	var panel_width := get_theme_stylebox("panel").get_minimum_size().x
	return ceilf((line.get_line_width() + panel_width) / get_theme_constant("units_per_pt", &"KitTokens"))


func content_height_pt(width_pt: float) -> float:
	var unit := float(get_theme_constant("units_per_pt", &"KitTokens"))
	var label: Label = $Message
	var panel := get_theme_stylebox("panel")
	var paragraph := TextParagraph.new()
	paragraph.alignment = label.horizontal_alignment
	paragraph.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	paragraph.justification_flags = TextServer.JUSTIFICATION_NONE
	paragraph.text_overrun_behavior = label.text_overrun_behavior
	paragraph.max_lines_visible = label.max_lines_visible
	paragraph.line_spacing = label.get_theme_constant("line_spacing")
	paragraph.add_string(label.text, label.get_theme_font("font"), label.get_theme_font_size("font_size"), label.language)
	paragraph.width = maxf(1.0, width_pt * unit - panel.get_minimum_size().x)
	var text_height := paragraph.get_size().y
	return maxf(SIZE_PT.y, ceilf((text_height + panel.get_minimum_size().y) / unit))
