## Плашка «Реликвии» над боем: слово «Реликвии» и пары «значок и значение» (здоровье босса, время боя).
## Значок пары без значения не показывается (разбор 30.11.2026: значок реликвий читался как пустое здоровье).
## Нулевая пара не показывается; обе нулевые — «Без эффекта». Ряд по центру слота.
## Касание открывает вкладку реликвий (target). Высота 30 pt, ширина по слоту.
extends Button

const NOTCH := preload("res://assets/ui/icons/ui_separator_notch_bone_2x.png")
const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const Ink := preload("res://ui/kit/kit_ink.gd")
const Locale := preload("res://core/locale.gd")
const DeviceSettings = preload("res://core/device_settings.gd")
const STATES := [&"normal", &"empty", &"hover", &"pressed", &"focus"]
const PLATE_HEIGHT_PT := 30.0
const ICON_PT := 20.0
const ENTRY_ICON_PT := 48.0
const INSET_PT := 8.0
const MIN_FONT_RATIO := 0.75
## Значки реликвий рисует Codex; пока их нет — знак лечения отряда и песочные часы полосы таймера.
const HEALTH_ICON_PATH := "res://assets/ui/icons/relic_health_2x.png"
const HEALTH_FALLBACK := "res://assets/ui/icons/squad_heal_2x.png"
const TIME_ICON_PATH := "res://assets/ui/icons/relic_time_2x.png"
const TIME_FALLBACK := "res://assets/ui/bars/bar_hourglass_2x.png"
const COPY_KEYS := {
	"none": "kit.relic_plate.no_effect",
	"name": "kit.tab.relics",
	"health": "kit.relic_plate.boss_health",
	"time": "kit.relic_plate.battle_time",
}

## Куда ведёт касание; экран открывает этот раздел по сигналу pressed.
@export var target := "tab.relics"
## Ширина слота в pt; 0 — ширину задаёт родитель.
@export var slot_width_pt := 0:
	set(value):
		slot_width_pt = maxi(0, value)
		update_minimum_size()

var _health_text := ""
var _time_text := ""
var _language := "ru"
var _language_explicit := false
var _shown_state: StringName = &""

@onready var _plate: Panel = $Plate
@onready var _row: HBoxContainer = $Plate/Row
@onready var _name: Label = $Plate/Row/Name
@onready var _health_icon: TextureRect = $Plate/Row/HealthIcon
@onready var _health: Label = $Plate/Row/Health
@onready var _divider: TextureRect = $Plate/Row/Divider
@onready var _time_icon: TextureRect = $Plate/Row/TimeIcon
@onready var _time: Label = $Plate/Row/Time
@onready var _focus_edge: Panel = $Plate/FocusEdge
@onready var _entry: HBoxContainer = $Plate/Entry
@onready var _entry_icon: TextureRect = $Plate/Entry/Icon
@onready var _entry_title: Label = $Plate/Entry/Copy/Title
@onready var _entry_detail: Label = $Plate/Entry/Copy/Detail


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _language != active:
			_language = active
			if is_node_ready():
				_refresh()


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_layout()


func _on_language_changed(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_refresh()


func _active_language() -> String:
	return _language if _language_explicit else Locale.get_language()


func _ready() -> void:
	var blank := StyleBoxEmpty.new()
	for slot: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled", &"focus"]:
		add_theme_stylebox_override(slot, blank)
	_health_icon.texture = Ink.texture_or(HEALTH_ICON_PATH, HEALTH_FALLBACK)
	_time_icon.texture = Ink.texture_or(TIME_ICON_PATH, TIME_FALLBACK)
	_focus_edge.add_theme_stylebox_override(&"panel", get_theme_stylebox(&"focus", &"SecondaryButton"))
	_row.add_theme_constant_override("separation", get_theme_constant("small_gap", Builder.TOKEN_TYPE))
	for icon: TextureRect in [_health_icon, _time_icon]:
		icon.custom_minimum_size = Vector2.ONE * ICON_PT * Builder.UNITS_PER_PT
	for event: Signal in [button_down, button_up, mouse_entered, mouse_exited, focus_entered, focus_exited]:
		event.connect(_refresh, CONNECT_DEFERRED)
	_entry_icon.custom_minimum_size = Vector2.ONE * ENTRY_ICON_PT * Builder.UNITS_PER_PT
	_entry.add_theme_constant_override("separation", get_theme_constant("control_gap", Builder.TOKEN_TYPE))
	_entry.minimum_size_changed.connect(_layout, CONNECT_DEFERRED)
	resized.connect(_layout)
	_refresh()


## Витрина и коллекция: в широком слоте описание переносится под названием.
func set_entry(title: String, detail: String, texture: Texture2D) -> void:
	_row.hide()
	_entry.show()
	_entry_icon.texture = texture
	_entry_icon.visible = texture != null
	_entry_title.text = title
	_entry_detail.text = detail
	_entry_detail.visible = not detail.is_empty()
	accessibility_name = title
	accessibility_description = detail
	_refresh()


func set_entry_price(currency: String, amount: String, exact: String) -> void:
	var price: Control = $Plate/Entry/Price
	price.set_money(amount, currency)
	price.show()


## Пустые строки или «0» в обоих значениях — «Без эффекта».
func set_values(health_text: String, time_text: String) -> void:
	_health_text = health_text
	_time_text = time_text
	if is_node_ready():
		_refresh()


## У Button свойство language занято, поэтому язык подписи задаёт set_locale.
func set_locale(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = true
	if is_node_ready():
		_refresh()


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func set_state(value: StringName) -> bool:
	if value not in STATES:
		return false
	_shown_state = value
	if value == &"empty":
		_health_text = ""
		_time_text = ""
	if is_node_ready():
		_refresh()
	return true


func is_empty() -> bool:
	return _blank(_health_text) and _blank(_time_text)


## «0», «+0 %», «0 с» и пустая строка — нет действия.
static func _blank(text: String) -> bool:
	var digits := RegEx.create_from_string("[1-9]")
	return digits.search(text) == null


func _get_minimum_size() -> Vector2:
	var touch := float(get_theme_constant("touch_target", Builder.TOKEN_TYPE))
	var height := PLATE_HEIGHT_PT * Builder.UNITS_PER_PT
	return Vector2(slot_width_pt * Builder.UNITS_PER_PT, maxf(touch, height))


func _refresh() -> void:
	if not is_node_ready():
		return
	var active_lang := _active_language()
	_language = active_lang
	var down := _shown_state == &"pressed" or get_draw_mode() in [DRAW_PRESSED, DRAW_HOVER_PRESSED]
	var hovered := _shown_state == &"hover" or (_shown_state.is_empty() and get_draw_mode() == DRAW_HOVER)
	var style := get_theme_stylebox(&"panel", &"RelicPlate")
	_plate.add_theme_stylebox_override(&"panel", style)
	var brightness := Builder.PRIMARY_PRESSED_BUTTON_DIM if down else (Builder.BUTTON_HOVER_BRIGHTNESS if hovered else 1.0)
	_plate.self_modulate = Color(brightness, brightness, brightness)
	_focus_edge.visible = _shown_state == &"focus" or has_focus(true)
	if _entry.visible:
		_entry_title.language = active_lang
		_entry_detail.language = active_lang
		_layout()
		return
	var name_copy := Locale.tr_for(active_lang, COPY_KEYS.name)
	var none_copy := Locale.tr_for(active_lang, COPY_KEYS.none)
	var empty := is_empty()
	_name.text = name_copy
	var show_health := not _blank(_health_text)
	var show_time := not _blank(_time_text)
	_health_icon.texture = Ink.texture_or(HEALTH_ICON_PATH, HEALTH_FALLBACK)
	_health_icon.visible = show_health
	_health.visible = show_health or empty
	_health.text = none_copy if empty else _health_text
	_divider.visible = show_health and show_time
	_time_icon.visible = show_time
	_time.visible = show_time
	_time.text = _time_text
	for label: Label in [_name, _health, _time]:
		label.language = _language
	var parts: PackedStringArray = []
	if show_health:
		parts.append(Locale.tr_for(active_lang, COPY_KEYS.health, {"value": _health_text}))
	if show_time:
		parts.append(Locale.tr_for(active_lang, COPY_KEYS.time, {"value": _time_text}))
	accessibility_name = name_copy + ": " + (none_copy if empty else ", ".join(parts))
	_layout()


func _layout() -> void:
	if not is_node_ready():
		return
	var units := float(Builder.UNITS_PER_PT)
	var down := _shown_state == &"pressed" or get_draw_mode() in [DRAW_PRESSED, DRAW_HOVER_PRESSED]
	var inset := INSET_PT * units
	var shift := Builder.PRESS_SHIFT_PT * units if down else 0.0
	if _entry.visible:
		_plate.position = Vector2.ZERO
		_plate.size = size
		_entry.position = Vector2(inset, inset + shift)
		_entry.size = (size - Vector2.ONE * 2.0 * inset).max(Vector2.ZERO)
		# Контейнер строки учитывает высоту перенесённого текста, значка и плашки цены.
		custom_minimum_size.y = maxf(_get_minimum_size().y, _entry.get_combined_minimum_size().y + 2.0 * inset)
		return
	var height := PLATE_HEIGHT_PT * units
	_plate.position = Vector2(0, floorf((size.y - height) * 0.5))
	_plate.size = Vector2(size.x, height)
	_row.position = Vector2(inset, shift)
	_row.size = Vector2(maxf(0.0, size.x - 2.0 * inset), height)
	# Слот не растёт от текста: подписи сжимаются до 75 % роли, остальное обрезается многоточием.
	var base := get_theme_font_size("font_size", &"RelicPlateLabel")
	var font := get_theme_font("font", &"RelicPlateLabel")
	var font_size := base
	while font_size > roundi(base * MIN_FONT_RATIO) and _row_width(font, font_size) > _row.size.x:
		font_size -= 1
	_divider.texture = NOTCH
	_divider.custom_minimum_size = Vector2(3.5 / 12.0, 1.0) * font_size * 0.95
	for label: Label in [_name, _health, _time]:
		if font_size == label.get_theme_font_size("font_size"):
			continue
		if font_size == base:
			label.remove_theme_font_size_override("font_size")
		else:
			label.add_theme_font_size_override("font_size", font_size)


func _row_width(font: Font, font_size: int) -> float:
	var gap := float(_row.get_theme_constant("separation"))
	var width := 0.0
	var count := 0
	for child: Control in _row.get_children():
		if not child.visible:
			continue
		count += 1
		if child is Label:
			width += font.get_string_size((child as Label).text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		else:
			width += child.custom_minimum_size.x
	return width + gap * maxi(0, count - 1)
