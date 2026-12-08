extends TextureButton

signal step_changed(index: int)

const Builder = preload("res://ui/theme/soulmarked_theme.gd")
const Locale = preload("res://core/locale.gd")
const KitButton = preload("res://ui/kit/kit_button.gd")
const DOT := preload("res://assets/ui/icons/tab_notification_dot_2x.png")
const DeviceSettings = preload("res://core/device_settings.gd")
# Вторичный стиль: охра у кнопок покупки, шаг не должен читаться как цена.
const TYPE := &"SecondaryButton"
const STATES := [&"normal", &"hover", &"pressed", &"focus", &"disabled"]
## Полные подписи шагов — для доступного имени и подсказки.
const LABEL_KEYS := [
	"kit.step_button.x1", "kit.step_button.x10", "kit.step_button.x25", "kit.step_button.x100",
	"kit.step_button.to_ability", "kit.step_button.max",
]
## На кнопке — короткая форма, чтобы все шаги помещались в один слот 100 pt.
const SHORT_LABEL_KEYS := [
	"kit.step_button.x1", "kit.step_button.x10", "kit.step_button.x25", "kit.step_button.x100",
	"kit.step_button.to_ability_short", "kit.step_button.max",
]
## Постоянная ширина по умолчанию: смена шага не двигает шапку «Отряда» (решение владельца 30.11.2026).
## Раскладка может задать слот шире (`slot_width_pt`): ширина всё равно не зависит от подписи и состояния.
const SLOT_WIDTH_PT := 100
const SIDE_PAD_PT := 13
const MIN_FONT_PT := 12

@export var repeat_on_hold := false
## Роль подписи: в списке настроек значение того же кегля, что название строки.
@export var label_type: StringName = &"StepLabel"
## Рамка заполняет всю ширину узла и берёт высоту кнопки рядом: полоса покупки карточки (рамка 0 — кнопка шапки).
@export var fill_frame := false
@export var slot_width_pt := SLOT_WIDTH_PT:
	set(value):
		slot_width_pt = maxi(0, value)
		if is_node_ready():
			_update_frame_width()
## Точка в верхнем правом углу кнопки: у «Максимум» — ранг по карману хотя бы у одного героя (QA2 №15).
@export var notification_dot := false:
	set(value):
		notification_dot = value
		if is_node_ready():
			_update_dot()
@export var frame_height_pt := 36:
	set(value):
		frame_height_pt = KitButton.slot_height(value)
		if is_node_ready():
			_update_frame_width()

var _state: StringName = &"normal"
var _step := 0
## Варианты по кругу: ключи полных и коротких подписей. По умолчанию — шаг покупки.
var _label_keys: Array = LABEL_KEYS
var _short_label_keys: Array = SHORT_LABEL_KEYS
var _language := "ru"
var _language_explicit := false
var _repeat: Timer

@onready var _frame: NinePatchRect = $Frame
@onready var _focus_frame: NinePatchRect = $FocusFrame
@onready var _label: Label = $Frame/Label
@onready var _focus_style := get_theme_stylebox("focus", TYPE) as StyleBoxTexture


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _language != active:
			_language = active
			if is_node_ready():
				_update_label()


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_update_frame_width()


func _on_language_changed(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_update_label()


func _active_language() -> String:
	return _language if _language_explicit else Locale.get_language()


func _ready() -> void:
	_label.theme_type_variation = label_type
	_apply_surface(_focus_frame, _focus_style)
	for changed: Signal in [mouse_entered, mouse_exited, focus_entered, focus_exited, button_down, button_up]:
		changed.connect(_sync_input_state, CONNECT_DEFERRED)
	pressed.connect(_advance_step)
	if repeat_on_hold:
		action_mode = ACTION_MODE_BUTTON_PRESS
		_repeat = Timer.new()
		add_child(_repeat)
		_repeat.timeout.connect(_repeat_step)
		button_down.connect(func() -> void: _repeat.start(0.35))
		button_up.connect(_repeat.stop)
	_label.minimum_size_changed.connect(_update_frame_width)
	_update_label()
	_apply_state()
	_update_dot()


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func set_state(value: StringName) -> void:
	if value not in STATES:
		return
	_state = value
	if is_node_ready():
		_apply_state()


## Вариант — ключ или словарь с ключом и параметрами перевода.
func set_options(label_keys: Array) -> void:
	_label_keys = label_keys
	_short_label_keys = label_keys
	set_step(_step)


func set_step(index: int) -> void:
	_step = posmod(index, _label_keys.size())
	if is_node_ready():
		_update_label()


func get_step() -> int:
	return _step


func set_language(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = true
	if is_node_ready():
		_update_label()


func set_enabled(enabled: bool) -> void:
	disabled = not enabled
	_sync_input_state()


## В группе отдельных шагов кнопка сохраняет рамку выбранного значения.
func set_selected(selected: bool) -> void:
	set_pressed_no_signal(selected)
	if is_node_ready():
		_sync_input_state()


func set_labels_visible(flag: bool) -> void:
	_label.visible = flag


func _advance_step() -> void:
	set_step(_step + 1)
	step_changed.emit(_step)


func _repeat_step() -> void:
	if disabled or not is_pressed():
		_repeat.stop()
		return
	_advance_step()
	_repeat.start(0.06)


func _update_label() -> void:
	_language = _active_language()
	_label.language = _language
	_label.text = _translate_option(_short_label_keys[_step])
	accessibility_name = _translate_option(_label_keys[_step])
	_update_frame_width()


func _translate_option(option: Variant) -> String:
	if option is Dictionary:
		return Locale.tr_for(_language, option.key, option.params)
	return Locale.tr_for(_language, option)


func _update_frame_width() -> void:
	var touch := get_theme_constant("touch_target", Builder.TOKEN_TYPE)
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	var width := float(slot_width_pt * units)
	_fit_label(width - 2 * SIDE_PAD_PT * units)
	var height := float(frame_height_pt * units)
	var use_minimum := size.is_equal_approx(custom_minimum_size)
	custom_minimum_size = Vector2(maxf(touch, width), maxf(touch, height))
	if use_minimum:
		size = custom_minimum_size
	for frame: NinePatchRect in [_frame, _focus_frame]:
		frame.offset_top = -height * 0.5
		frame.offset_bottom = height * 0.5
	if fill_frame:
		for frame: NinePatchRect in [_frame, _focus_frame]:
			frame.anchor_left = 0.0
			frame.anchor_right = 1.0
		_frame.offset_left = 0.0
		_frame.offset_right = 0.0
		_focus_frame.offset_left = -_focus_style.get_expand_margin(SIDE_LEFT)
		_focus_frame.offset_right = _focus_style.get_expand_margin(SIDE_RIGHT)
		_focus_frame.offset_top = _frame.offset_top - _focus_style.get_expand_margin(SIDE_TOP)
		_focus_frame.offset_bottom = _frame.offset_bottom + _focus_style.get_expand_margin(SIDE_BOTTOM)
		return
	_frame.offset_left = -width * 0.5
	_frame.offset_right = width * 0.5
	_focus_frame.offset_left = _frame.offset_left - _focus_style.get_expand_margin(SIDE_LEFT)
	_focus_frame.offset_right = _frame.offset_right + _focus_style.get_expand_margin(SIDE_RIGHT)
	_focus_frame.offset_top = _frame.offset_top - _focus_style.get_expand_margin(SIDE_TOP)
	_focus_frame.offset_bottom = _frame.offset_bottom + _focus_style.get_expand_margin(SIDE_BOTTOM)


## Точка-пометка: рисунок кита, как у вкладок, у правого верхнего угла рамки; ширину не меняет.
func _update_dot() -> void:
	var dot := _frame.get_node_or_null("Dot") as TextureRect
	if not notification_dot:
		if dot != null:
			dot.hide()
		return
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	if dot == null:
		dot = TextureRect.new()
		dot.name = "Dot"
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.texture = DOT
		dot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		dot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_frame.add_child(dot)
	var side := 12.0 * units
	dot.anchor_left = 1.0
	dot.anchor_right = 1.0
	dot.anchor_top = 0.0
	dot.anchor_bottom = 0.0
	dot.offset_left = -side - 2.0 * units
	dot.offset_right = -2.0 * units
	dot.offset_top = 2.0 * units
	dot.offset_bottom = 2.0 * units + side
	dot.show()


func _fit_label(available: float) -> void:
	var font := get_theme_font("font", label_type)
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	# Кегль по слоту, как у соседних кнопок (К1): S и M 14, L 18, сжатие до 12.
	var base: int = Builder.BUTTON_SLOTS[KitButton.slot_for_height(frame_height_pt)].font * units
	var font_size := base
	while font_size > MIN_FONT_PT * units and font.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > available:
		font_size -= 1
	if font_size != _label.get_theme_font_size("font_size"):
		_label.add_theme_font_size_override("font_size", font_size)


func _apply_state() -> void:
	var body := get_theme_stylebox(&"normal" if _state == &"focus" else _state, TYPE) as StyleBoxTexture
	_apply_surface(_frame, body)
	_focus_frame.visible = _state == &"focus" or (toggle_mode and button_pressed)
	# Подпись золотом на сланце, в нажатом состоянии слегка темнее.
	var ink := get_theme_color("accent_gold", Builder.TOKEN_TYPE)
	if _state == &"disabled":
		ink = get_theme_color("font_disabled_color", TYPE)
	_label.add_theme_color_override("font_color", ink.darkened(0.18) if _state == &"pressed" else ink)
	var shift := (body.get_margin(SIDE_TOP) - body.get_margin(SIDE_BOTTOM)) * 0.5
	_label.offset_top = shift
	_label.offset_bottom = shift


func _apply_surface(target: NinePatchRect, style: StyleBoxTexture) -> void:
	target.texture = style.texture
	target.region_rect = style.region_rect
	target.self_modulate = style.modulate_color
	target.draw_center = style.draw_center
	target.axis_stretch_horizontal = style.axis_stretch_horizontal as NinePatchRect.AxisStretchMode
	target.axis_stretch_vertical = style.axis_stretch_vertical as NinePatchRect.AxisStretchMode
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		target.set_patch_margin(side, roundi(style.get_texture_margin(side)))


func _sync_input_state() -> void:
	var mode := get_draw_mode()
	if disabled:
		set_state(&"disabled")
	elif mode in [DRAW_PRESSED, DRAW_HOVER_PRESSED]:
		set_state(&"pressed")
	elif has_focus(true):
		set_state(&"focus")
	else:
		set_state(&"hover" if mode == DRAW_HOVER else &"normal")
