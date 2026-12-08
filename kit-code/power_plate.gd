extends PanelContainer

signal pressed

const NOTCH := preload("res://assets/ui/icons/ui_separator_notch_bone_2x.png")
const Tip := preload("res://ui/kit/tip.gd")
const Builder = preload("res://ui/theme/soulmarked_theme.gd")
const Locale = preload("res://core/locale.gd")
const DeviceSettings = preload("res://core/device_settings.gd")
const TOKEN_TYPE := &"KitTokens"
const READOUT_STATES := [&"normal", &"empty", &"loading"]
const ACTION_STATES := [&"hover", &"pressed", &"focus"]
## Слоты плашки силы по схемам: 112 pt в «Отряде», 170 pt в бою (kit.md, работа 20). Число не меняет ширину.
const SLOT_WIDTH_PT := {&"SquadPower": 112, &"": 170}
const MIN_FONT_RATIO := 0.7
const NumberFit = preload("res://ui/kit/number_fit.gd")

var _swords_text := "1.23B"
var _palm_text := "45.6M"
var _state: StringName = &"normal"
var _locale := "ru"
var _language_explicit := false
var _units := float(Builder.UNITS_PER_PT)

@export var clickable := true:
	set(value):
		clickable = value
		if not clickable and _state in ACTION_STATES:
			_state = &"normal"
		if is_node_ready():
			_update_input()
			_update_display()

@export var surface: StringName:
	set(value):
		surface = value
		if is_node_ready():
			_update_display()

## Ширина слота в pt; 0 — по виду: 112 в «Отряде», 170 в бою.
@export var slot_width_pt := 0:
	set(value):
		slot_width_pt = maxi(0, value)
		if is_node_ready():
			_update_display()

@onready var _row: HBoxContainer = $Content/Row
@onready var _swords: Label = $Content/Row/SwordsValue
@onready var _palm: Label = $Content/Row/PalmValue
@onready var _divider: TextureRect = $Content/Row/Divider
@onready var _loading: Control = $Content/Row/Loading
@onready var _focus_edge: Panel = $Content/FocusEdge
@onready var _hit_target: Button = $Content/HitTarget


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _locale != active:
			_locale = active
			if is_node_ready():
				_update_display()


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_update_display()


func _on_language_changed(code: String) -> void:
	_locale = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_update_display()


func _active_language() -> String:
	return _locale if _language_explicit else Locale.get_language()


func _ready() -> void:
	_units = get_theme_constant("units_per_pt", TOKEN_TYPE)
	_loading.modulate = get_theme_color("surface_0", TOKEN_TYPE)
	_focus_edge.add_theme_stylebox_override("panel", get_theme_stylebox("focus", &"PrimaryButton"))
	_hit_target.pressed.connect(func() -> void: pressed.emit())
	for event: Signal in [_hit_target.mouse_entered, _hit_target.mouse_exited, _hit_target.button_down,
			_hit_target.button_up, _hit_target.focus_entered, _hit_target.focus_exited]:
		event.connect(_update_display, CONNECT_DEFERRED)
	resized.connect(_resize_hit_target)
	_row.minimum_size_changed.connect(_size_to_content)
	_update_input()
	_update_display()
	_resize_hit_target()


func set_values(swords_text: String, palm_text: String) -> void:
	_swords_text = swords_text
	_palm_text = palm_text
	if is_node_ready():
		_update_display()


func set_language(locale: String) -> void:
	_locale = "en" if locale.to_lower() == "en" else "ru"
	_language_explicit = true
	if is_node_ready():
		_update_display()


func get_states() -> PackedStringArray:
	var states := PackedStringArray(READOUT_STATES)
	if clickable:
		states.append_array(PackedStringArray(ACTION_STATES))
	return states


func set_state(value: StringName) -> bool:
	if value not in get_states():
		return false
	_state = value
	if is_node_ready():
		_update_display()
	return true


func get_state() -> StringName:
	return _state


func get_slot_width_pt() -> int:
	if slot_width_pt > 0:
		return slot_width_pt
	return SLOT_WIDTH_PT[&"SquadPower"] if surface == &"SquadPower" else SLOT_WIDTH_PT[&""]


func _size_to_content() -> void:
	var height := _body_height()
	custom_minimum_size = Vector2(get_slot_width_pt() * _units, height)


## Подпись «Отряда» без плашки: поля у торцов ей не нужны.
func _side_pad() -> float:
	return 8.0 if surface == &"SquadPower" else 30.0


func _body_height() -> float:
	return (30.0 if surface == &"SquadPower" else 28.0) * _units


func _update_input() -> void:
	_hit_target.mouse_filter = Control.MOUSE_FILTER_STOP if clickable else Control.MOUSE_FILTER_IGNORE
	_hit_target.focus_mode = Control.FOCUS_ALL if clickable else Control.FOCUS_NONE
	_hit_target.disabled = not clickable
	# Справка (Св-74): касание проходит сквозь плашку в удар по врагу, а не съедается ею.
	if not clickable:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		for node: Node in find_children("*", "Control", true, false):
			(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		mouse_filter = Control.MOUSE_FILTER_STOP


func _resize_hit_target() -> void:
	var target_height := get_theme_constant("touch_target", TOKEN_TYPE)
	var half_height := maxf(size.y, target_height) / 2.0
	var extra_width := maxf(0.0, target_height - size.x) * 0.5
	_hit_target.offset_left = -extra_width
	_hit_target.offset_right = extra_width
	_hit_target.offset_top = -half_height
	_hit_target.offset_bottom = half_height


func _update_display() -> void:
	_locale = _active_language()
	var paired := not _palm_text.is_empty()
	var factor := _body_height() / 94.0
	var role := &"SquadPowerLabel" if surface == &"SquadPower" else &"BattlePowerLabel"
	for label: Label in [_swords, _palm]:
		label.theme_type_variation = role
	# Насечка кита вместо «|» шрифтом (К2): кость на светлой плите.
	_divider.texture = NOTCH
	_divider.custom_minimum_size = Vector2(3.5 / 12.0, 1.0) * 40.0 * factor
	_row.get_node("SwordsIcon").custom_minimum_size = Vector2(117.0 / 120.0, 1.0) * 54.0 * factor
	_row.get_node("PalmIcon").custom_minimum_size = Vector2(120.0 / 119.0, 1.0) * 53.0 * factor
	_row.add_theme_constant_override("separation", roundi((19.0 if paired else 17.0) * factor))
	# Начало строки: значок в постоянном месте у левого торца, число слева направо за ним.
	_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	_row.offset_left = _side_pad() * factor
	_row.offset_right = -_side_pad() * factor
	var loading := _state == &"loading"
	var empty := _state == &"empty"
	_swords.text = "0" if empty else _swords_text
	_palm.text = "0" if empty else _palm_text
	_swords.language = _locale
	_palm.language = _locale
	_swords.visible = not loading
	_row.get_node("SwordsIcon").visible = not loading
	_palm.visible = paired and not loading
	_row.get_node("PalmIcon").visible = _palm.visible
	_divider.visible = _palm.visible
	_loading.visible = loading
	for label: Label in [_swords, _palm]:
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		# Число не режется движком: суффикс порядка важнее поля (number_fit, №19).
		label.clip_text = false
		label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_fit_numbers(role)

	var hovered := _state == &"hover" or (clickable and _hit_target.is_hovered())
	var down := _state == &"pressed" or (clickable and _hit_target.is_pressed())
	_focus_edge.visible = _state == &"focus" or (clickable and _hit_target.has_focus(true))
	var brightness := 1.0
	var shift := ((15.0 if paired else 17.0) - 23.0) * factor * 0.5
	if down:
		brightness = Builder.PRIMARY_PRESSED_BUTTON_DIM
		shift += Builder.PRESS_SHIFT_PT * _units
	elif hovered:
		brightness = Builder.BUTTON_HOVER_BRIGHTNESS
	self_modulate = Color(brightness, brightness, brightness)
	_row.offset_top = shift
	_row.offset_bottom = shift

	var action := Locale.tr_for(_locale, "kit.power_plate.breakdown")
	if loading:
		accessibility_name = Locale.tr_for(
			_locale,
			"kit.power_plate.summary.squad_and_tap_updating" if paired else "kit.power_plate.summary.squad_updating",
		)
	elif paired:
		accessibility_name = Locale.tr_for(_locale, "kit.power_plate.summary.squad_and_tap", {
			"squad": _swords.text, "tap": _palm.text,
		})
	else:
		accessibility_name = Locale.tr_for(_locale, "kit.power_plate.summary.squad", {
			"squad": _swords.text,
		})
	_hit_target.accessibility_name = "%s: %s" % [action, accessibility_name]
	Tip.bind(_hit_target, action if clickable else "", [_hit_target.accessibility_name])
	_size_to_content()


## Слот постоянный: длинные числа уменьшаются до 70 % роли, а не раздвигают плашку.
func _fit_numbers(role: StringName) -> void:
	var units := _units
	var factor := _body_height() / 94.0
	var available := get_slot_width_pt() * units - 2.0 * _side_pad() * factor
	var font := get_theme_font("font", role)
	var base := get_theme_font_size("font_size", role)
	var fixed := 0.0
	var gaps := 0
	var texts: Array[String] = []
	for child: Control in _row.get_children():
		if not child.visible:
			continue
		gaps += 1
		if child == _swords or child == _palm:
			texts.append((child as Label).text)
		elif child is Label:
			fixed += font.get_string_size((child as Label).text, HORIZONTAL_ALIGNMENT_LEFT, -1, base).x
		else:
			fixed += child.custom_minimum_size.x
	available -= fixed + _row.get_theme_constant("separation") * maxi(0, gaps - 1)
	var font_size := base
	while font_size > roundi(base * MIN_FONT_RATIO):
		var needed := 0.0
		for text in texts:
			needed = maxf(needed, font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
		if needed * texts.size() <= available:
			break
		font_size -= 1
	# На 70 % не поместилось: мантисса короче, суффикс остаётся («1.04af» → «1.0af» → «1af»).
	if not texts.is_empty():
		var room := available / texts.size()
		for label: Label in [_swords, _palm]:
			if not label.visible:
				continue
			for copy: String in NumberFit.shorter_forms(label.text):
				label.text = copy
				if font.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= room:
					break
	for label: Label in [_swords, _palm]:
		if font_size == label.get_theme_font_size("font_size"):
			continue
		if font_size == base:
			label.remove_theme_font_size_override("font_size")
		else:
			label.add_theme_font_size_override("font_size", font_size)
