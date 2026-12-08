extends Button

const Tip := preload("res://ui/kit/tip.gd")
const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const StateMarks := preload("res://ui/kit/state_marks.gd")
const Locale := preload("res://core/locale.gd")
const DeviceSettings := preload("res://core/device_settings.gd")
const SoftShadow := preload("res://ui/kit/soft_shadow.gd")
const Money := preload("res://ui/kit/money.gd")
const DISABLED_ICON := preload("res://ui/theme/disabled_button_icon.gdshader")
const STATES := [&"normal", &"pressed", &"disabled", &"focus", &"locked", &"loading", &"hover"]
const STYLE_SLOTS := [&"normal", &"pressed", &"disabled", &"hover", &"hover_pressed", &"focus"]
const PRICE_REFERENCE_HEIGHT_PT := 56
## Знаки кнопок навигации: «←» назад и «×» закрыть — те же рисунки, что у полосы режима и окна.
const GLYPHS := {
	&"back": preload("res://assets/ui/icons/hud_back_2x.png"),
	&"close": preload("res://assets/ui/icons/hud_close_2x.png"),
}
## Знак перед подписью — 0,42 высоты рамки: 20 pt у вторичной кнопки 48 pt.
const GLYPH_RATIO := 0.42
const SHORT_INK := Color(0.62, 0.1, 0.06)
## С припиской строк три.
const THREE_LINE_RATIO := 0.215

## Слот кнопки К1 (kit-buttons-rule): S 36 / M 44 / L 56. Другая высота прижимается к ближайшему слоту.
## Резерв кольца ожидания слева и справа у L в слоте фиксированной ширины.
const RING_RESERVE_PT := 24

@export var frame_height_pt := 44:
	set(value):
		frame_height_pt = slot_height(value)
		if is_node_ready():
			_ready_geometry()
## Кегль малой подписи кита для длинного действия в фиксированном слоте.
@export var compact_label := false
## Узкий слот цены: подпись сверху, значок и цена в собственной строке.
@export var stack_price := false
@export var label_variation: StringName
## Поля подписи внутри рамки в pt; отрицательное — из темы (content_inset вида кнопки).
## Узкие кнопки навигации листа («← К отряду», «Все · 7») берут 12 pt, чтобы знамя между ними не сжималось.
@export var content_inset_pt := -1.0
## Поле слота слева и справа, pt, для узкого слота с длинной подписью (сегмент); отрицательное — поле кита.
@export var slot_inset_pt := -1.0
@export var action_label := "":
	set(value):
		action_label = value
		_refresh()
## Причина неактивной кнопки для подсказки и экранного читателя. Пусто — причина на экране уже написана рядом
## (или её нет): подсказка не показывается, а не говорит «временно недоступно» поверх подписи.
@export var disabled_reason := "":
	set(value):
		disabled_reason = value
		_refresh()
@export var unlock_condition := "kit.kit_button.permission_required":
	set(value):
		unlock_condition = value
		_refresh()
@export var price := "":
	set(value):
		price = value
		_refresh()
## Валюта цены: id рисунка currency_*.
@export var currency := "gold":
	set(value):
		currency = value
		_refresh()
## Средств не хватает: число цены красное.
@export var price_short := false:
	set(value):
		price_short = value
		_refresh()
## Вторая строка подписи между названием и ценой: нужна, когда название с припиской не влезает в слот.
@export var note := "":
	set(value):
		note = value
		_refresh()
@export var subtitle := "":
	set(value):
		subtitle = value
		_refresh()
## Знак в начале подписи: "back" — «←», "close" — «×», пусто — без знака; своя текстура — leading_icon.
@export var leading_glyph: String = "":
	set(value):
		leading_glyph = value
		_refresh()
@export var leading_icon: Texture2D:
	set(value):
		leading_icon = value
		_refresh()
## Медальон 36 pt слева у кромки кнопки L (череп «Вызвать босса»): рисунок вместе со своим гнездом, подпись
## сдвигается правее, ширину слота он не меняет (QA2 №10).
@export var medallion: Texture2D:
	set(value):
		medallion = value
		_refresh()
## Знак после подписи, например стрелка «Перейти».
@export var trailing_icon: Texture2D:
	set(value):
		trailing_icon = value
		_refresh()
@export var trailing_flip_h := false:
	set(value):
		trailing_flip_h = value
		_refresh()
## Подпись для чтения знака, если на самой кнопке вместо слов стоит короткое обозначение.
@export var accessibility_label := ""
@export var state: StringName:
	get:
		return _requested_state
	set(value):
		set_state(value)

var _requested_state: StringName = &"normal"
var _state: StringName = &"normal"
var _slot_width_pt := 0
var _frame_width := 0.0
var _inset := 0
static var _disabled_icon_material := ShaderMaterial.new()

@onready var _body: Panel = $Body
@onready var _focus_frame: Panel = $FocusFrame
@onready var _content: MarginContainer = $Content
@onready var _stack: VBoxContainer = $Content/Center/Stack
@onready var _first: HBoxContainer = _stack.get_node("First")
@onready var _second: HBoxContainer = _stack.get_node("Second")
@onready var _label: Label = _first.get_node("Label")
@onready var _detail: Label = _second.get_node("Detail")
@onready var _warning: TextureRect = _first.get_node("Warning")
@onready var _marks: StateMarks = _first.get_node("Marks")
const MEDALLION_PT := 36.0
const MEDALLION_GAP_PT := 6.0
const MEDALLION_EDGE_PT := 10.0
var _medallion: TextureRect
var _leading: TextureRect
var _trailing: TextureRect
var _money: Money
var _note: Label


static func slot_for_height(height_pt: int) -> StringName:
	if height_pt <= 40:
		return &"S"
	return &"M" if height_pt <= 50 else &"L"


static func slot_height(height_pt: int) -> int:
	return Builder.BUTTON_SLOTS[slot_for_height(height_pt)].height


func get_slot() -> StringName:
	return slot_for_height(frame_height_pt)


func _enter_tree() -> void:
	Builder.bind_device_settings()
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if is_node_ready():
		_refresh()


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_sync_label_font()
		_refresh()


func _label_role() -> StringName:
	if not label_variation.is_empty():
		return label_variation
	if compact_label:
		return &"LabelSmall"
	return &"PrimaryCompactLabel" if theme_type_variation == &"PrimaryButton" and frame_height_pt == 44 else theme_type_variation


## Цена стоит в строке с действием. У кнопки с припиской («+135ac урона») цена под ней, и кегль меньше:
## строк три.
func _price_below() -> bool:
	return not note.is_empty() and not price.is_empty()


func _note_size(role: StringName) -> int:
	return mini(get_theme_font_size("font_size", role), roundi(frame_height_pt * THREE_LINE_RATIO * get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)))


func _label_size() -> int:
	var base: int = Builder.BUTTON_SLOTS[get_slot()].font * get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	if _price_below():
		base = mini(base, roundi(frame_height_pt * THREE_LINE_RATIO * get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)))
	return base


func _sync_label_font() -> void:
	var face_role := &"PrimaryCompactLabel" if theme_type_variation == &"PrimaryButton" and frame_height_pt == 44 else theme_type_variation
	if not label_variation.is_empty():
		face_role = label_variation
	_label.add_theme_font_override("font", get_theme_font("font", face_role))
	_label.add_theme_font_size_override("font_size", _label_size())


func _on_language_changed(_code: String) -> void:
	_refresh()


func _ready() -> void:
	var type := theme_type_variation
	var primary := type == &"PrimaryButton"
	var content_scale := frame_height_pt / float(PRICE_REFERENCE_HEIGHT_PT) if primary else 1.0
	_inset = _slot_inset()
	var gap := get_theme_constant("small_gap", Builder.TOKEN_TYPE)
	_sync_label_font()
	for row: HBoxContainer in [_first, _second]:
		row.add_theme_constant_override("separation", gap)
	_stack.add_theme_constant_override("separation", 0)
	var icon_width := get_theme_constant("content_icon", type)
	if icon_width > 0:
		_warning.custom_minimum_size = Vector2.ONE * icon_width
		var icon_gap := get_theme_constant("content_gap", type)
		if primary:
			_second.add_theme_constant_override("separation", roundi(icon_gap * content_scale))
		else:
			_first.add_theme_constant_override("separation", icon_gap)
	_note = Label.new()
	_note.name = "Note"
	_note.visible = false
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stack.add_child(_note)
	_stack.move_child(_note, _second.get_index())
	_medallion = _make_slot("Medallion")
	_medallion.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(_medallion)
	_leading = _make_slot("Leading")
	_first.add_child(_leading)
	_first.move_child(_leading, _label.get_index())
	_trailing = _make_slot("Trailing")
	_first.add_child(_trailing)
	_first.move_child(_trailing, _label.get_index() + 1)
	SoftShadow.under(_body)
	_disabled_icon_material.shader = DISABLED_ICON
	_focus_frame.add_theme_stylebox_override("panel", theme.get_stylebox("focus", type))
	var empty := StyleBoxEmpty.new()
	begin_bulk_theme_override()
	for slot: StringName in STYLE_SLOTS:
		add_theme_stylebox_override(slot, empty)
	end_bulk_theme_override()
	for event: Signal in [button_down, button_up, focus_entered, focus_exited, mouse_entered, mouse_exited]:
		event.connect(_sync_interaction, CONNECT_DEFERRED)
	resized.connect(_place_frame)
	_stack.minimum_size_changed.connect(_update_geometry)
	_apply_state(state)


func _slot_inset() -> int:
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	if slot_inset_pt >= 0.0:
		return roundi(slot_inset_pt * units)
	return Builder.BUTTON_SLOTS[get_slot()].inset * units


func _ready_geometry() -> void:
	_inset = _slot_inset()
	_apply_state(_state)


func _make_slot(node_name: String) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = node_name
	slot.visible = false
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	slot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return slot


func _place_money() -> void:
	if _money == null:
		_money = Money.new()
		_money.name = "Price"
		_stack.add_child(_money)
	var home: BoxContainer = _stack if stack_price or not note.is_empty() else _first
	if _money.get_parent() != home:
		_money.reparent(home, false)
	if home == _stack:
		_stack.move_child(_money, _second.get_index())


func set_leading_glyph(glyph: String) -> void:
	leading_glyph = glyph


func set_frame_width_pt(width: int) -> void:
	_slot_width_pt = maxi(0, width)
	if is_node_ready():
		_update_geometry()


func get_content_width_pt() -> int:
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	return ceili((_stack.get_combined_minimum_size().x + 2 * _inset) / float(units))


func _update_geometry() -> void:
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	var touch := get_theme_constant("touch_target", Builder.TOKEN_TYPE)
	if _slot_width_pt > 0:
		_fit_slot_label(_label, _first, _label_size())
		if _note.visible:
			_fit_slot_label(_note, null, _note_size(_detail_role()))
		_fit_slot_label(_detail, _second, get_theme_font_size("font_size", _detail_role()))
	var text_width := _stack.get_combined_minimum_size().x
	_frame_width = _slot_width_pt * units if _slot_width_pt > 0 else get_content_width_pt() * units
	var fitted := size.is_equal_approx(custom_minimum_size)
	custom_minimum_size = Vector2(_frame_width, frame_height_pt * units).max(Vector2.ONE * touch)
	if fitted:
		size = custom_minimum_size
	var reserve := RING_RESERVE_PT * units if _slot_width_pt > 0 and get_slot() == &"L" else 0
	var padding_x := clampi(floori((_frame_width - text_width) * 0.5), 0, _inset + reserve)
	_content.add_theme_constant_override("margin_left", maxi(padding_x, roundi(_medallion_left())))
	_content.add_theme_constant_override("margin_right", padding_x)
	_place_frame()


## Кегль уменьшается внутри слота; увеличение текста не расширяет кнопку.
func _fit_slot_label(label: Label, row: HBoxContainer, base: int) -> void:
	var room := _slot_room(label, row)
	var font := label.get_theme_font("font")
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	var floor_size: int = Builder.BUTTON_SLOTS[get_slot()].min_font * units
	var fitted := base
	while fitted > floor_size and font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x > room:
		fitted -= 1
	fitted = maxi(fitted, mini(base, floor_size))
	if label.get_theme_font_size("font_size") != fitted:
		label.add_theme_font_size_override("font_size", fitted)
	var text_width := ceilf(font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x)
	# Порядок К1: сжатие, затем перенос (только L, одна подпись без цены), затем «…».
	# Одно слово не переносится: перенос такого текста схлопывал подпись до нулевой высоты («Подтвердить» пропадало).
	var wrap := label == _label and get_slot() == &"L" and text_width > room and row == _first \
			and label.text.strip_edges().contains(" ") \
		and price.is_empty() and note.is_empty() and not _leading.visible and not _trailing.visible
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	label.max_lines_visible = 2 if wrap else -1
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.custom_minimum_size.x = room if wrap else minf(room, text_width)


func _room_with_reserve(reserve: int, units: int) -> float:
	var room := float(_slot_width_pt * units - 2 * (_inset + reserve))
	if _medallion_left() > 0.0:
		room = float(_slot_width_pt * units - _medallion_left() - _inset - reserve)
	return room


## Ширина строки внутри слота: слот без полей и без соседних знаков строки.
func _slot_room(label: Label, row: HBoxContainer) -> float:
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	var reserve := RING_RESERVE_PT * units if get_slot() == &"L" else 0
	var room := _room_with_reserve(reserve, units)
	if reserve > 0 and not label.text.is_empty():
		# Узкий слот L: резерв кольца ожидания по 24 pt с каждой стороны съедал подпись («Куп», «Продавец на…»).
		# Подпись важнее кольца: если со слота резерв не помещает слово, резерв снимается.
		var floor_size: int = Builder.BUTTON_SLOTS[get_slot()].min_font * units
		var need := label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, floor_size).x
		if need > room:
			reserve = 0
			room = _room_with_reserve(0, units)
	var others := 0
	if row != null:
		for child: Control in row.get_children():
			if child != label and child.visible:
				room -= child.get_combined_minimum_size().x
				others += 1
		room -= others * row.get_theme_constant("separation")
	return maxf(1.0, room)


## Помещается ли название в одну строку слота кеглем кита, без сжатия шрифта.
func fits_slot(copy: String) -> bool:
	if _slot_width_pt <= 0 or not is_node_ready():
		return true
	var role := _label_role()
	var font := get_theme_font("font", role)
	return font.get_string_size(_localized_copy(copy), HORIZONTAL_ALIGNMENT_LEFT, -1, _label_size()).x <= _slot_room(_label, _first)


## Кольцо ожидания у L: левый резерв 24 pt, по центру высоты рамки.
func _place_ring_reserve(active: bool) -> void:
	if not active or _marks.get_parent() != self:
		return
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	var ring := 20.0 * units
	_marks.size = Vector2.ONE * ring
	_marks.position = Vector2(_body.position.x + _inset + (RING_RESERVE_PT * units - ring) * 0.5, _body.position.y + (_body.size.y - ring) * 0.5).floor()


## Левый край подписи при медальоне: кромка, рисунок и зазор; 0 — медальона нет.
func _medallion_left() -> float:
	if _medallion == null or medallion == null:
		return 0.0
	return (MEDALLION_EDGE_PT + MEDALLION_PT + MEDALLION_GAP_PT) * get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)


func _place_frame() -> void:
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	# Экран может снять минимальный размер кнопки: запас под касание считается от рамки, а не от него.
	var touch := get_theme_constant("touch_target", Builder.TOKEN_TYPE)
	var frame_size := Vector2(size.x - maxi(0, touch - _frame_width), frame_height_pt * units)
	var origin := ((size - frame_size) * 0.5).floor()
	for control: Control in [_body, _focus_frame, _content]:
		control.position = origin
		control.size = frame_size
	_place_ring_reserve(_marks.get_parent() == self)
	if _medallion != null:
		_medallion.visible = medallion != null and _state != &"loading"
		_medallion.texture = medallion
		var side := MEDALLION_PT * units
		_medallion.size = Vector2.ONE * side
		_medallion.position = (origin + Vector2(MEDALLION_EDGE_PT * units, (frame_size.y - side) * 0.5)).floor()
		_medallion.modulate = get_theme_color("icon_disabled_color", theme_type_variation) if _state == &"disabled" else Color.WHITE


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func get_state() -> StringName:
	return _state


func set_state(value: StringName) -> bool:
	if value not in STATES:
		return false
	_requested_state = value
	if is_node_ready():
		_sync_interaction()
	else:
		_state = value
	return true


func set_label(copy: String) -> void:
	action_label = copy


func _localized_copy(value: String) -> String:
	return Locale.tr_key(value) if Locale.has_key(value) else value


func set_price(copy: String) -> void:
	price = copy


func _sync_interaction() -> void:
	var next := state
	if state == &"normal":
		var mode := get_draw_mode()
		if mode in [DRAW_PRESSED, DRAW_HOVER_PRESSED]:
			next = &"pressed"
		elif has_focus(true):  # скрытый фокус открытия окна (grab_focus(true)) кромку не показывает
			next = &"focus"
		elif mode == DRAW_HOVER:
			next = &"hover"
	if next != _state:
		_apply_state(next)


func _refresh() -> void:
	if is_node_ready():
		_apply_state(_state)


func _detail_role() -> StringName:
	if theme_type_variation != &"PrimaryButton":
		return &"Caption"
	if _state == &"locked":
		return &"PrimaryUnlockLabel"
	return &"PrimaryCompactPriceLabel" if frame_height_pt == 44 else &"PrimaryPriceLabel"


func _apply_state(value: StringName) -> void:
	_state = value
	set_meta("kit_state", String(value))
	var type := theme_type_variation
	var primary := type == &"PrimaryButton"
	var locked := value == &"locked"
	var waiting := value == &"loading"
	disabled = value == &"disabled" or locked or waiting
	# Кольцо ожидания и его задержку 300 мс (К6) ведёт `state_marks`; кнопка только ставит состояние.
	var ringing := waiting
	# У L кольцо стоит в левом резерве 24 pt, подпись и цена остаются на месте; у M кольцо вместо цены, у S вместо подписи.
	var in_reserve := ringing and get_slot() == &"L"
	var loading := ringing and not in_reserve
	var style := theme.get_stylebox(&"normal" if value == &"focus" else value, type)
	_body.add_theme_stylebox_override("panel", style)
	_focus_frame.visible = value == &"focus"

	var shift := roundi((style.get_margin(SIDE_TOP) - style.get_margin(SIDE_BOTTOM)) * 0.5)
	_content.add_theme_constant_override("margin_top", 2 * shift)
	_content.add_theme_constant_override("margin_bottom", 0)

	var ink := get_theme_color(Builder.button_text_key(value), type)
	_label.add_theme_color_override("font_color", ink)
	var detail_type := _detail_role()
	_detail.add_theme_font_override("font", get_theme_font("font", detail_type))
	_detail.add_theme_font_size_override("font_size", get_theme_font_size("font_size", detail_type))
	_detail.add_theme_color_override("font_color", get_theme_color("font_color", detail_type) if locked else ink)
	var active_lang := Locale.get_language()
	_label.language = active_lang
	_detail.language = active_lang
	var action_copy := _localized_copy(action_label)
	var unlock_copy := _localized_copy(unlock_condition)
	_label.text = unlock_copy if locked and not primary else action_copy
	_label.visible = (not locked if primary else not loading) and not _label.text.is_empty()
	_warning.visible = type == &"DangerButton" and not locked and not loading
	var disabled_icon := value == &"disabled"
	var icon_ink := get_theme_color("icon_disabled_color", type)
	_warning.modulate = icon_ink if disabled_icon else (ink if value == &"pressed" else Color.WHITE)
	var leading_texture: Texture2D = leading_icon if leading_icon != null else GLYPHS.get(StringName(leading_glyph))
	var glyph_side: int = int(Builder.BUTTON_SLOTS[get_slot()].icon) * get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	_leading.texture = leading_texture
	_trailing.texture = trailing_icon
	_trailing.flip_h = trailing_flip_h
	for slot: TextureRect in [_leading, _trailing]:
		slot.visible = slot.texture != null and not loading and not (locked and primary)
		slot.custom_minimum_size = Vector2.ONE * glyph_side
		slot.modulate = icon_ink if disabled_icon else Color.WHITE
	for icon: TextureRect in [_warning, _leading, _trailing]:
		icon.material = _disabled_icon_material if disabled_icon else null
	_note.add_theme_font_override("font", _label.get_theme_font("font"))
	_note.add_theme_font_size_override("font_size", _note_size(detail_type))
	_note.add_theme_color_override("font_color", ink)
	_note.language = active_lang
	_note.text = _localized_copy(note)
	_note.visible = primary and not locked and not loading and not _note.text.is_empty()
	_detail.text = (unlock_copy if locked else "") if primary else _localized_copy(subtitle)
	_detail.visible = not loading and not _detail.text.is_empty()

	var marks_row := _second if primary and loading else _first
	if in_reserve:
		if _marks.get_parent() != self:
			_marks.reparent(self, false)
	elif _marks.get_parent() != marks_row:
		_marks.reparent(marks_row, false)
		marks_row.move_child(_marks, 0)
	if _trailing.visible:
		# Знак после подписи не прижимается к тексту («К бою ×»).
		_first.add_theme_constant_override("separation", get_theme_constant("control_gap", Builder.TOKEN_TYPE))
	_sync_label_font()
	_apply_price(price.is_empty() or loading or locked, ink)
	_marks.visible = locked or ringing
	if _marks.visible:
		_marks.set_state(value)
		_marks.mark_size = 20.0 if in_reserve else _marks.mark_size
	_second.visible = _detail.visible or (primary and loading)
	_update_geometry()
	_place_ring_reserve(in_reserve)
	accessibility_name = (action_copy + " " + price).strip_edges() if not locked and not loading else action_copy
	if not accessibility_label.is_empty():
		accessibility_name = _localized_copy(accessibility_label)
	match value:
		&"disabled": accessibility_description = _localized_copy(disabled_reason)
		&"locked": accessibility_description = unlock_copy
		&"loading": accessibility_description = Locale.tr_key("kit.action.confirming")
		_: accessibility_description = _detail.text if not primary else ""
	Tip.bind(self, accessibility_description if value in [&"disabled", &"locked"] else "", [_label.text, _detail.text])


func _apply_price(hidden: bool, ink: Color) -> void:
	if not hidden or _money != null:
		_place_money()
		_money.visible = not hidden
		_money.set_money(price, currency)
		_money.size_pt = _price_size_pt()
		_money.ink = SHORT_INK if price_short and _state != &"disabled" else ink
		# Недоступная цена тусклее, но валюта узнаётся по цвету.
		_money.modulate = Color(0.8, 0.8, 0.8, 0.9) if _state == &"disabled" else Color.WHITE
		if note.is_empty() and not stack_price:
			_first.add_theme_constant_override("separation", get_theme_constant("control_gap", Builder.TOKEN_TYPE))


func _price_size_pt() -> float:
	if stack_price and note.is_empty():
		return minf(16.0, frame_height_pt * 0.3)
	if note.is_empty():
		return _label.get_theme_font_size("font_size") / float(Builder.UNITS_PER_PT)
	return minf(17.0, frame_height_pt * THREE_LINE_RATIO)
