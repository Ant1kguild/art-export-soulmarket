extends HBoxContainer

const Locale = preload("res://core/locale.gd")

signal back_requested

const NOTE_KEYS := {&"empty": "kit.mode_bar.no_attempts", &"loading": "kit.mode_bar.updating"}
const BACK_NAME_KEY := "kit.mode_bar.back_to_path"
const STATES := [&"normal", &"empty", &"loading"]
const REFERENCE_HEIGHT := 110.0
const REFERENCE_FIELDS := Vector4(44, 27, 43, 35)
const SWORDS_HEIGHT := 42.0
const SWORDS_INK_FRACTION := 120.0 / 128.0

var _titles: Dictionary = {}
var _locale := "ru"
var _language_explicit := false
var _remaining := 0
var _total := 0
var _state := &"loading"

@onready var _title_slot: Control = $TitleSlot
@onready var _title_plate: PanelContainer = $TitleSlot/mode_title
@onready var _title: Label = $TitleSlot/mode_title/Title
@onready var _attempts: PanelContainer = $attempts
@onready var _readout: VBoxContainer = $attempts/Readout
@onready var _row: HBoxContainer = $attempts/Readout/Row
@onready var _swords: TextureRect = $attempts/Readout/Row/Swords
@onready var _spinner: Control = $attempts/Readout/Row/Loading
@onready var _count: Label = $attempts/Readout/Row/Count
@onready var _note: Label = $attempts/Readout/Note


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
	var height := get_theme_constant("frame_height")
	_title_plate.custom_minimum_size.y = height
	_title_slot.custom_minimum_size.y = height
	_swords.custom_minimum_size = Vector2.ONE * roundf(height * SWORDS_HEIGHT / REFERENCE_HEIGHT / SWORDS_INK_FRACTION)
	var title_style := _title_plate.get_theme_stylebox("panel").duplicate() as StyleBoxTexture
	title_style.content_margin_left *= 0.5
	title_style.content_margin_right *= 0.5
	_title_plate.add_theme_stylebox_override("panel", title_style)
	_title_slot.resized.connect(_fit_title, CONNECT_DEFERRED)
	$back.pressed.connect(func() -> void: back_requested.emit())
	_refresh()


func set_mode(titles: Dictionary) -> void:
	_titles = titles.duplicate()
	if is_node_ready():
		_refresh()


func set_attempts(remaining: int, total: int) -> void:
	_remaining = remaining
	_total = total
	set_state(&"empty" if remaining == 0 else &"normal")


func set_language(locale: String) -> void:
	_locale = "en" if locale.to_lower() == "en" else "ru"
	_language_explicit = true
	if is_node_ready():
		_refresh()


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func get_state() -> StringName:
	return _state


func set_state(state: StringName) -> bool:
	if state not in STATES:
		return false
	_state = state
	if is_node_ready():
		_refresh()
	return true


func _refresh() -> void:
	var active_lang := _active_language()
	_locale = active_lang
	var waiting := _state == &"loading"
	_title.text = _titles.get(active_lang, "")
	_count.text = "%d/%d" % [0 if _state == &"empty" else _remaining, _total]
	_note.text = Locale.tr_for(active_lang, NOTE_KEYS[_state]) if NOTE_KEYS.has(_state) else ""
	_swords.visible = not waiting
	_spinner.visible = waiting
	_count.visible = not waiting
	_note.visible = not _note.text.is_empty()
	for label: Label in [_title, _count, _note]:
		label.language = _locale
	$back.accessibility_name = Locale.tr_for(_locale, BACK_NAME_KEY)
	_fit_title()
	_fit_attempts()


func _fit_title() -> void:
	var font := _title.get_theme_font("font")
	var font_size := _title.get_theme_font_size("font_size")
	var fields := _title_plate.get_theme_stylebox("panel").get_minimum_size()
	var natural_width := ceilf(font.get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + fields.x)
	var width := minf(_title_slot.size.x, natural_width) if _title_slot.size.x > 0 else natural_width
	_title.size.x = maxf(1, width - fields.x)
	var height := maxf(get_theme_constant("frame_height"), _title.get_minimum_size().y + fields.y)
	_title_plate.size = Vector2(width, height)
	_title_slot.custom_minimum_size.y = height


func _fit_attempts() -> void:
	var height := get_theme_constant("frame_height")
	var fields := REFERENCE_FIELDS * height / REFERENCE_HEIGHT
	var gap := _row.get_theme_constant("separation")
	var style := theme.get_stylebox("panel", &"ModeAttempts").duplicate() as StyleBoxTexture
	if not _note.visible:
		# Поля ряда до видимых глифов. Низ и верх задают сдвиг строки.
		style.content_margin_bottom = roundf(fields.w - fields.y)
		style.content_margin_left = roundf(fields.x)
		style.content_margin_right = roundf(fields.z)
	else:
		style.content_margin_left = gap
		style.content_margin_right = gap
	_attempts.add_theme_stylebox_override("panel", style)
	_readout.add_theme_constant_override("separation", -gap if _note.visible else 0)
	_attempts.custom_minimum_size = Vector2(0, height)
