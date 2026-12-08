extends TextureButton

const Builder = preload("res://ui/theme/soulmarked_theme.gd")
const StateMarks = preload("res://ui/kit/state_marks.gd")
const Locale = preload("res://core/locale.gd")
const DeviceSettings = preload("res://core/device_settings.gd")
const THEME_TYPE := &"Tabs"
const BLOCKED_STATES := [&"disabled", &"locked", &"loading"]
const SUPPORTED_STATES := [&"normal", &"hover", &"pressed", &"focus", &"selected", &"notification", &"locked"]
const DISABLED_ICON := preload("res://ui/theme/disabled_button_icon.gdshader")
## Закрытое место нижней панели: серый рисунок, замок и подпись; условие — «Откроется на этапе N»
## (решение владельца 30.11.2026, четыре постоянных места и «Ещё» без подмены).
const UNLOCK_KEY := "kit.tab.opens_at_stage"
const LOCKED_ICON_TONE := Color(0.62, 0.62, 0.62)
static var _grey_material: ShaderMaterial

var _state: StringName = &"normal"
var _input_state: StringName = &"normal"
var _label_inset := -1
## Ширина места в единицах темы; подпись уменьшается, чтобы с полями поместиться в неё (0 — без ограничения).
var _fit_width := 0.0
## Общий размер шрифта подписи от панели (0 — роль темы): у всех пяти мест подписи одного кегля.
var _forced_font_size := 0
var _overflow_inset := -1.0
## Подпись не мельче 70 % роли: дальше она обрезается многоточием, а не прижимается к шву рамки.
const MIN_LABEL_RATIO := 0.7
## Нижняя граница кегля подписи — 12 pt (kit.md, «Исключения по кеглю»: вкладки не исключение).
const MIN_LABEL_PT := 12
## Шов рамки стоит в 3–4 pt от края: подпись может занять поле до этой границы, но не заходит на шов.
const STITCH_CLEAR_PT := 4.5
const GLYPH_SPACING := -2
static var _tight_fonts := {}
var _language := "ru"
var _language_explicit := false
var _label_key := ""
var _unlock_caption := ""

## Этап открытия места; больше нуля — подпись условия в подсказке и доступном описании.
@export var unlock_stage := 0:
	set(value):
		unlock_stage = maxi(0, value)
		if is_node_ready():
			_apply_unlock_copy()

@export var state: StringName:
	get:
		return _state
	set(value):
		set_state(value)

@export var icon_texture: Texture2D:
	set(value):
		icon_texture = value
		if is_node_ready():
			_icon.texture = value
			_apply_appearance()

@export var icon_height_ratio := 65.0 / 155.0

@export_range(0, 99) var counter_value := 0:
	set(value):
		counter_value = clampi(value, 0, 99)
		if is_node_ready():
			_apply_mark()

@export var notification_dot := false:
	set(value):
		notification_dot = value
		if is_node_ready():
			_apply_mark()

@onready var _frame: Panel = $Frame
@onready var _focus_frame: Panel = $FocusFrame
@onready var _content: Control = $Content
@onready var _icon: TextureRect = $Content/Icon
@onready var _label: Label = $Content/Label
@onready var _marks: StateMarks = $Content/StateMarks
@onready var _dot: TextureRect = $Content/Dot
@onready var _selection_hint: TextureRect = $Content/SelectionHint


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _language != active:
			_language = active
			if is_node_ready():
				_apply_language_copy()


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_forced_font_size = 0
		_layout_label()
		_apply_mark()


func _on_language_changed(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_apply_language_copy()


func _active_language() -> String:
	return _language if _language_explicit else Locale.get_language()


func _ready() -> void:
	_icon.texture = icon_texture
	var active_lang := _active_language()
	_language = active_lang
	if Locale.has_key(_label.text):
		_label_key = _label.text
		_label.language = active_lang
		_label.text = Locale.tr_for(active_lang, _label_key)
	_label.minimum_size_changed.connect(_layout_label)
	accessibility_name = _label.text
	for changed: Signal in [mouse_entered, mouse_exited, focus_entered, focus_exited, button_down, button_up]:
		changed.connect(_sync_input, CONNECT_DEFERRED)
	set_state(_state)


func _units() -> float:
	return get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)


func _metric(name: StringName) -> int:
	return get_theme_constant(name, THEME_TYPE)


func _get_minimum_size() -> Vector2:
	var inset := _current_inset() if _overflow_inset < 0.0 else floori(_overflow_inset)
	return Vector2(get_width_with_inset(inset), custom_minimum_size.y)


func get_width_with_inset(inset: int) -> float:
	var width := float(get_theme_constant("touch_target", Builder.TOKEN_TYPE))
	if _label:
		var content_width := maxf(_label.get_minimum_size().x, _icon.offset_right - _icon.offset_left)
		width = maxf(width, ceilf(content_width + 2 * inset))
	return width


func _current_inset() -> int:
	return _metric(&"label_inset") if _label_inset < 0 else _label_inset


## Место панели задаёт ширину: подпись с полями label_inset не шире slot_width (единицы темы).
func fit_label(slot_width: float) -> void:
	if not is_equal_approx(_fit_width, slot_width):
		_fit_width = slot_width
		_layout_label()


## Наибольший кегль подписи (единицы темы), при котором она с полями inset помещается в slot_width;
## не меньше MIN_LABEL_PT.
func fitted_font_size(slot_width: float, inset: int) -> int:
	var base := get_theme_font_size("font_size", &"TabLabel")
	var font := tight_font(get_theme_font("font", &"SelectedTabLabel" if _state == &"selected" else &"TabLabel"))
	var room := slot_width - 2.0 * inset
	var font_size := base
	while font_size > _min_font_size(base) and font.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > room:
		font_size -= 1
	return font_size


## Шрифт подписи с межбуквенным шагом GLYPH_SPACING (единицы темы; −2 = −1 pt), общий на все вкладки.
static func tight_font(font: Font) -> Font:
	if font == null or font is FontVariation and (font as FontVariation).spacing_glyph == GLYPH_SPACING:
		return font
	if not _tight_fonts.has(font):
		var variation := FontVariation.new()
		variation.base_font = font
		variation.spacing_glyph = GLYPH_SPACING
		_tight_fonts[font] = variation
	return _tight_fonts[font]


func _min_font_size(base: int) -> int:
	return mini(base, maxi(roundi(base * MIN_LABEL_RATIO), MIN_LABEL_PT * Builder.UNITS_PER_PT))


func set_label_font_size(font_size: int) -> void:
	if _forced_font_size != font_size:
		_forced_font_size = font_size
		_layout_label()


func set_label_inset(inset: int) -> void:
	if _label_inset != inset:
		_label_inset = inset
		_layout_label()


func get_states() -> PackedStringArray:
	return PackedStringArray(SUPPORTED_STATES)


func set_icon(texture: Texture2D) -> void:
	if texture != null:
		icon_texture = texture


func set_language(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = true
	if is_node_ready():
		_apply_language_copy()


func _apply_language_copy() -> void:
	var active_lang := _active_language()
	_language = active_lang
	_label.language = active_lang
	if not _label_key.is_empty():
		_label.text = Locale.tr_for(active_lang, _label_key)
		accessibility_name = _label.text
	_apply_unlock_copy()


func set_label(text: String, language: String = "ru") -> void:
	var label: Label = $Content/Label
	_language = "en" if language == "en" else "ru"
	_language_explicit = true
	label.language = _language
	if Locale.has_key(text, _language):
		_label_key = text
		label.text = Locale.tr_for(_language, _label_key)
	else:
		_label_key = ""
		label.text = text
	accessibility_name = label.text
	_apply_unlock_copy()


## Закрывает место до этапа stage: серый значок, замок, подпись остаётся; 0 открывает место.
func set_locked(stage: int) -> void:
	_unlock_caption = ""
	unlock_stage = maxi(0, stage)
	if unlock_stage > 0:
		set_state(&"locked")
	elif _state == &"locked":
		set_state(&"normal")


## Задаёт рассчитанное закрытое состояние и подпись условия без вычисления порога в компоненте.
func set_locked_state(locked: bool, caption: String = "") -> void:
	_unlock_caption = caption if locked else ""
	unlock_stage = 0
	if locked:
		set_state(&"locked")
		_apply_unlock_copy()
	elif _state == &"locked":
		set_state(&"normal")


func is_locked() -> bool:
	return _state == &"locked"


## Подпись условия для экрана: подсказка, сообщение по касанию закрытого места.
func get_unlock_caption() -> String:
	if not _unlock_caption.is_empty():
		return _unlock_caption
	return Locale.tr_for(_active_language(), UNLOCK_KEY, {"stage": unlock_stage}) if unlock_stage > 0 else ""


func _apply_unlock_copy() -> void:
	var caption := get_unlock_caption() if _state == &"locked" else ""
	accessibility_description = caption


func set_state(value: StringName) -> void:
	if not Builder.TAB_VARIATIONS.has(value):
		push_error(Locale.tr_key("kit.tab.unknown_state", {"state": value, "previous": _state}))
		return
	_state = value
	set_meta("kit_state", String(value))
	if is_node_ready():
		disabled = value in BLOCKED_STATES
		_apply_appearance()
		_apply_mark()
		_apply_unlock_copy()


func get_state() -> StringName:
	return _state


func get_view_set() -> Dictionary:
	var surface := _frame.get_theme_stylebox("panel") as StyleBoxTexture
	var mark := ""
	var mark_size_pt := 0.0
	if _dot.visible:
		mark = "dot"
		mark_size_pt = _dot.size.x / _units()
	elif _marks.visible:
		mark = {"LockBadge": "lock", "NewDiamond": "new", "CounterBadge": "counter", "LoadingRing": "loading"}[String(_marks.mark)]
		mark_size_pt = _marks.get_mark_size_pt(_marks.mark)
	return {
		"background": surface.texture.resource_path,
		"icon_size_pt": _icon.size.x / _units(),
		"icon_visible": _icon.visible,
		"icon_texture": _icon.texture.resource_path if _icon.texture else "",
		"label_visible": _label.visible,
		"label_text": _label.text,
		"label_color": _label.get_theme_color("font_color").to_html(),
		"muted": _state in [&"disabled", &"locked"],
		"content_shift_pt": _content.offset_top / _units(),
		"focus_frame": _focus_frame.visible,
		"selected_edge": _state == &"selected",
		"mark": mark,
		"mark_size_pt": mark_size_pt,
		"counter_text": str(_marks.count) if mark == "counter" else "",
		"minimum_size_pt": _get_minimum_size() / _units(),
	}


func set_labels_visible(enabled: bool) -> void:
	var alpha := 1.0 if enabled else 0.0
	_label.self_modulate.a = alpha
	($Content/StateMarks/CounterBadge/Count as Label).self_modulate.a = alpha


func _sync_input() -> void:
	match get_draw_mode():
		DRAW_PRESSED, DRAW_HOVER_PRESSED:
			_input_state = &"pressed"
		DRAW_HOVER:
			_input_state = &"hover"
		_:
			_input_state = &"normal"
	_apply_appearance()


func _apply_appearance() -> void:
	var appearance := _state
	if _state in [&"normal", &"new", &"notification", &"selected"] and _input_state != &"normal":
		appearance = _input_state
	_frame.theme_type_variation = Builder.TAB_VARIATIONS[&"selected" if _state == &"selected" else appearance]
	var focused := _state == &"focus" or (has_focus(true) and not disabled)
	_focus_frame.visible = focused
	# Нажатие сдвигает содержимое, корпус размера не меняет.
	var shift := _units() if appearance == &"pressed" else 0.0
	_content.offset_top = shift
	_content.offset_bottom = shift

	var height := custom_minimum_size.y
	var icon_height := height * icon_height_ratio if icon_texture else 0.0
	var aspect := icon_texture.get_size().aspect() if icon_texture else 1.0
	var half_icon_width := icon_height * aspect * 0.5
	_icon.offset_left = -half_icon_width
	_icon.offset_right = half_icon_width
	_icon.offset_top = height * 16.0 / 153.0
	_icon.offset_bottom = _icon.offset_top + icon_height

	var muted := _state in [&"disabled", &"locked"]
	var ink := get_theme_color("text_disabled" if _state == &"disabled" else "text_primary", Builder.TOKEN_TYPE)
	_label.theme_type_variation = &"SelectedTabLabel" if _state == &"selected" else &"TabLabel"
	_label.add_theme_color_override("font_color", ink)
	# Рисунок значка серый, а не залитый цветом текста: силуэт и фактура остаются читаемыми.
	if _grey_material == null:
		_grey_material = ShaderMaterial.new()
		_grey_material.shader = DISABLED_ICON
	# R1: у закрытого рисунок серый яркостью 0,55, подпись остаётся читаемой. Недоступное (disabled) — прежний вид.
	var locked := _state == &"locked"
	if locked:
		StateMarks.apply_locked_look(_icon, true)
		# Плита вкладки только обесцвечена: темнеет рисунок, а не вся вкладка.
		_frame.material = _grey_material
		_frame.self_modulate = Color.WHITE
	else:
		_icon.material = _grey_material if muted else null
		_frame.material = _grey_material if muted else null
		_icon.self_modulate = LOCKED_ICON_TONE if muted else Color.WHITE
		_frame.self_modulate = Color.WHITE
	_layout_label()


func _layout_label() -> void:
	var inset := _current_inset()
	var center := custom_minimum_size.y * (1.0 - (29.0 + 19.0 / 2.0) / 153.0) if icon_texture else custom_minimum_size.y * 0.5
	var half_line := _label.get_minimum_size().y * 0.5
	_shrink_label(inset)
	half_line = _label.get_minimum_size().y * 0.5
	var label_inset: float = inset if _overflow_inset < 0.0 else _overflow_inset
	_label.offset_left = label_inset
	_label.offset_right = -label_inset
	_label.offset_top = center - half_line
	_label.offset_bottom = center + half_line
	custom_minimum_size = _get_minimum_size()


func _shrink_label(inset: int) -> void:
	_overflow_inset = -1.0
	_label.remove_theme_font_size_override("font_size")
	_label.remove_theme_font_override("font")
	# У всех подписей вкладок межбуквенный шаг чуть уже: 12 pt «Инвентарь» с полями 8 pt в месте 78 pt.
	var font := tight_font(_label.get_theme_font("font"))
	_label.add_theme_font_override("font", font)
	_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	if _fit_width <= 0.0:
		return
	var room := _fit_width - 2.0 * inset
	if _forced_font_size > 0:
		_label.add_theme_font_size_override("font_size", _forced_font_size)
		var text_width := font.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _forced_font_size).x
		if text_width > room:
			# Кегль не опускается ниже 12 pt: подпись берёт часть поля, но не ближе STITCH_CLEAR_PT к краю.
			var clear := STITCH_CLEAR_PT * Builder.UNITS_PER_PT
			_overflow_inset = maxf(clear, floorf((_fit_width - text_width) * 0.5))
			if text_width > _fit_width - 2.0 * clear:
				_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		return
	var base := _label.get_theme_font_size("font_size")
	var font_size := base
	while font_size > _min_font_size(base) and font.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > room:
		font_size -= 1
	if font_size != base:
		_label.add_theme_font_size_override("font_size", font_size)
	if font.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > room:
		_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS


func _apply_mark() -> void:
	# Галочка дублирует охряный край выбранной вкладки, отдельно от счётчика справа.
	_selection_hint.visible = _state == &"selected" and DeviceSettings.shared().colorblind_hints()
	var hint_side := float(_metric(&"dot_size"))
	var hint_inset := float(_metric(&"badge_inset"))
	_selection_hint.position = Vector2(hint_inset, _metric(&"badge_top"))
	_selection_hint.size = Vector2.ONE * hint_side
	var mark: StringName = StateMarks.MARK_BY_STATE.get(_state, &"")
	if mark.is_empty() and _state != &"disabled" and counter_value > 0:
		mark = &"CounterBadge"
	var dot := notification_dot and (mark.is_empty() or (mark == &"CounterBadge" and counter_value == 0))
	_dot.visible = dot
	_marks.visible = not mark.is_empty() and not dot
	if dot:
		var side := float(_metric(&"dot_size"))
		_place_mark(_dot, Vector2.ONE * side, _metric(&"dot_inset"), _metric(&"dot_top"))
	if _marks.visible:
		_marks.mark = mark
		_marks.count = counter_value if counter_value > 0 else 3
		var mark_size := _marks.get_combined_minimum_size()
		var inset := _metric(&"badge_inset") if mark != &"LoadingRing" else 0
		if mark == &"LockBadge" and icon_texture != null:
			# R1: жетон закрытого в правом нижнем углу рисунка вкладки.
			var right := custom_minimum_size.x * 0.5 + _icon.offset_left
			_place_mark(_marks, mark_size, roundi(right), roundi(_icon.offset_bottom - mark_size.y))
		else:
			# Вкладка без рисунка использует слот значка и не перекрывает подпись.
			_place_mark(_marks, mark_size, inset, _metric(&"badge_top"))


func _place_mark(control: Control, extent: Vector2, inset: int, top: int) -> void:
	control.offset_left = -inset - extent.x
	control.offset_right = -inset
	control.offset_top = top
	control.offset_bottom = top + extent.y
