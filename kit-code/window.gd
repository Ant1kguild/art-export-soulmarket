extends Control

const Locale = preload("res://core/locale.gd")
const DeviceSettings = preload("res://core/device_settings.gd")
const Builder = preload("res://ui/theme/soulmarked_theme.gd")
const SoftShadow = preload("res://ui/kit/soft_shadow.gd")
const Frame := preload("res://ui/kit/window_frame.gd")
const ModalScrim := preload("res://ui/kit/modal_scrim.gd")

signal close_requested
signal cancel_requested
signal confirm_requested
## Касание подложки вне плиты (Св-81). Закрывать ли окно, решает сцена.
signal scrim_pressed

enum State { NORMAL, EMPTY, LOADING, ERROR }

const STATES := [&"normal", &"empty", &"loading", &"error", &"disabled", &"locked", &"new", &"notification", &"focus"]
const REFERENCE_HEIGHT := 376.0
const SWIPE_CLOSE_PT := 56.0
const SAMPLE_HEIGHT_PT := 154
const REFERENCE_FIELDS := Vector4(107, 32, 56, 62)
const ACTION_NO_CONNECTION_KEY := "w.offline.no_connection"
const ERROR_NO_CONNECTION_KEY := "error.no_connection"
const COPY_KEYS := {
	"title": "kit.window.rank_up.title",
	"normal": "kit.window.rank_up.normal",
	"empty": "kit.window.rank_up.empty",
	"loading": "kit.window.rank_up.loading",
	"error": "kit.window.rank_up.error",
	"disabled": "kit.window.rank_up.disabled",
	"locked": "kit.window.rank_up.locked",
	"confirm": "kit.window.rank_up.confirm",
	"cancel": "kit.window.rank_up.cancel",
	"close": "kit.close_button.close",
}

@export var focus_on_open := true
@export var dismissible := true
@export var show_standard_actions := true
## Извещение: только плита принимает указатель, фон и клавиатура остаются доступны.
@export var top_notice := false
## Если сцена добавляет собственный Control с именем Content, окно предоставляет ей полноэкранную раму.
@export var full_screen := false
## Модальное окно экрана: собственный Content встаёт в тело окна под шапкой кита (знамя и «×»),
## плита заполняет прямоугольник окна. Без флага Content заменяет всю раму, как у «Возвращения».
@export var show_header := false
## Рама без плиты: под ней лежит сам экран (карта мира), нажатия проходят сквозь середину.
@export var hollow := false
## Подложка ModalScrim (Св-81): «auto» — у окна поверх экрана (не full_screen, не извещение, не рама карты);
## «on» — у модального окна-экрана (офлайн-доход, источники, перенос душ); «off» — без подложки.
@export_enum("auto", "on", "off") var scrim := "auto"

var _state: Variant = State.NORMAL
var _language := "ru"
var _language_explicit := false
var _title_overridden := false
var _content_overridden := false
var _fields := Vector4.ZERO
var _custom_full_screen := false
var _framed_content := false
var _copy_keys := COPY_KEYS.duplicate()
var _copy_params: Dictionary = {}
var _confirm_price := ""
var _confirm_price_text := ""
var _confirm_currency := "crystals"
var _action_only := false
var _action_danger := false
var _show_cancel := true
var _spending_enabled := true
var separate_cancel := false
var _shadow: Panel
var _swipe_origin := Vector2.ZERO
## -2 — нет касания, -1 — мышь, 0 и выше — индекс пальца.
var _swipe_pointer := -2
var _scrim: Control

@onready var _panel: PanelContainer = $Panel
@onready var _layout: VBoxContainer = $Panel/Layout
@onready var _header: Control = $Panel/Layout/Header
@onready var _body: VBoxContainer = $Panel/Layout/Body
@onready var _actions: BoxContainer = $Panel/Layout/Actions
@onready var _close: Button = $Panel/Layout/Header/CloseButton
@onready var _confirm: Button = $Panel/Layout/Actions/Confirm
@onready var _cancel: Button = $Panel/Layout/Actions/Cancel


func _ready() -> void:
	add_to_group(&"kit_window")
	resized.connect(_place_panel)
	if top_notice:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_scrim_enabled(scrim == "on" or (scrim == "auto" and not top_notice and not full_screen and not hollow))
	_header.show_close = dismissible
	_shadow = SoftShadow.make(26.0, 10.0, 0.8, 8.0)
	add_child(_shadow)
	move_child(_shadow, _panel.get_index())
	if hollow:
		_shadow.hide()
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		for node: Control in [_panel, $Panel/Inset, _layout, _body, _actions, $Panel/Layout/Body/Content]:
			node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_actions.visible = show_standard_actions
	_cancel.visible = _show_cancel
	if _action_danger:
		_confirm.theme_type_variation = &"DangerButton"
	var custom := get_node_or_null("Content") as Control
	if full_screen:
		for label: Label in _body.find_children("*", "Label", true, false):
			label.theme_type_variation = &"WindowMessageLarge"
		_framed_content = custom != null and show_header
		_custom_full_screen = custom != null and not show_header
		if _custom_full_screen:
			# Полноэкранная рама «Возвращения» сохраняет прежнюю сколотую плиту.
			_panel.theme_type_variation = &"WindowPanelClassic"
			$Panel/Inset.theme_type_variation = &"WindowInsetClassic"
			_layout.hide()
			_place_panel()
			return
		_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_body.alignment = BoxContainer.ALIGNMENT_CENTER
		if _framed_content:
			_body.alignment = BoxContainer.ALIGNMENT_BEGIN
			_actions.hide()
			var holder := $Panel/Layout/Body/Content as VBoxContainer
			holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
			custom.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			custom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			custom.size_flags_vertical = Control.SIZE_EXPAND_FILL
			custom.name = "Custom"
			custom.reparent(holder, false)
			set_content(custom)
	elif custom != null:
		custom.reparent($Panel/Layout/Body/Content, false)
		set_content(custom)

	_apply_geometry()
	_header.close_requested.connect(func() -> void: close_requested.emit())
	_cancel.pressed.connect(cancel)
	_confirm.pressed.connect(func() -> void:
		if _spending_enabled:
			confirm_requested.emit())

	_panel.minimum_size_changed.connect(_place_panel)
	visibility_changed.connect(_focus_on_open)
	_apply_state()
	_place_panel()
	_focus_on_open()


func cancel() -> void:
	if separate_cancel:
		cancel_requested.emit()
	else:
		close_requested.emit()


## Лист может включить свайп по шапке. Он вызывает тот же выход, что и «×».
func enable_header_swipe_close() -> void:
	_header.mouse_filter = Control.MOUSE_FILTER_STOP
	_header.gui_input.connect(_on_header_swipe)
	visibility_changed.connect(func() -> void: _swipe_pointer = -2)


func _on_header_swipe(event: InputEvent) -> void:
	if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		var pointer: int = event.index if event is InputEventScreenTouch else -1
		if event.pressed and _swipe_pointer == -2:
			_swipe_pointer = pointer
			_swipe_origin = event.position
		elif not event.pressed and _swipe_pointer == pointer:
			_swipe_pointer = -2
	elif (event is InputEventScreenDrag and event.index == _swipe_pointer) \
			or (event is InputEventMouseMotion and _swipe_pointer == -1):
		var delta: Vector2 = event.position - _swipe_origin
		if delta.y > SWIPE_CLOSE_PT * Frame.UNIT and delta.y > absf(delta.x):
			_swipe_pointer = -2
			_header.accept_event()
			close_requested.emit()


func set_title(text: String) -> void:
	_title_overridden = true
	$Panel/Layout/Header.title = text
	if is_node_ready():
		_place_panel()


## Вариант кита с постоянной шириной окна и кнопок для подтверждения цены.
func set_confirmation_copy(keys: Dictionary, params: Dictionary, exact_price: String,
		currency := "crystals") -> void:
	_copy_keys = COPY_KEYS.merged(keys, true)
	_copy_params = params.duplicate()
	_confirm_price = exact_price
	_confirm_price_text = str(params.get("price", exact_price))
	_confirm_currency = currency
	if is_node_ready():
		_apply_state()


## Вариант без цены. Настраивается перед добавлением окна в дерево.
func set_action_copy(keys: Dictionary, show_cancel: bool, dangerous: bool) -> void:
	_copy_keys = COPY_KEYS.merged(keys, true)
	_action_only = true
	_action_danger = dangerous
	_show_cancel = show_cancel


## Без связи подтверждение траты закрыто, отмена и крестик остаются доступными.
func set_spending_enabled(enabled: bool) -> void:
	if _spending_enabled == enabled:
		return
	_spending_enabled = enabled
	if is_node_ready():
		_apply_state()


func is_spending_enabled() -> bool:
	return _spending_enabled


## Шапка окна — компонент title_banner; «×» — компонент close_button.
func get_header() -> Control:
	return $Panel/Layout/Header


func get_close_button() -> Button:
	return $Panel/Layout/Header/CloseButton


func get_body() -> VBoxContainer:
	return $Panel/Layout/Body/Content


## Неблокирующее окно оставляет доступными элементы вокруг плиты.
func set_blocks_background(blocks: bool) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP if blocks else Control.MOUSE_FILTER_IGNORE
	if _scrim != null:
		_scrim.mouse_filter = mouse_filter


## Подложка под окном: одна на экран, стоит под верхним окном с подложкой (ModalScrim).
func set_scrim_enabled(enabled: bool) -> void:
	if enabled == (_scrim != null):
		return
	if enabled:
		_scrim = ModalScrim.attach(self)
		_scrim.mouse_filter = mouse_filter
		_scrim.pressed.connect(scrim_pressed.emit)
	else:
		ModalScrim.detach(self)
		_scrim = null


func has_scrim() -> bool:
	return _scrim != null


## Корень окна часто растянут на весь слой (окно пещеры, окна сцен) и перехватывал касание раньше подложки:
## касание вне плиты — то же касание подложки (№32, Св-81).
func _gui_input(event: InputEvent) -> void:
	if _scrim == null or mouse_filter == Control.MOUSE_FILTER_IGNORE:
		return
	var released: bool = (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed) \
		or (event is InputEventScreenTouch and not event.pressed)
	if released and not _panel.get_rect().has_point(event.position):
		accept_event()
		scrim_pressed.emit()


func set_state(value: Variant) -> void:
	if value is int:
		if value < 0 or value > State.ERROR:
			return
	elif not (value is String or value is StringName) or StringName(value) not in STATES:
		return
	_state = value
	if is_node_ready():
		_apply_state()


func get_state() -> Variant:
	return _state


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func set_content(node: Control) -> void:
	_content_overridden = true
	var content := $Panel/Layout/Body/Content as VBoxContainer
	for child in content.get_children():
		if child != node:
			content.remove_child(child)
			child.queue_free()
	if node != null and node.get_parent() != content:
		content.add_child(node)
	if node != null and _framed_content:
		node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if full_screen and node is Label:
		node.theme_type_variation = &"WindowMessageLarge"
	if is_node_ready():
		_place_panel()


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _language != active:
			_language = active
			if is_node_ready():
				_apply_state()


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready() and not _custom_full_screen:
		_apply_geometry()
		_place_panel()


func _on_language_changed(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_apply_state()


func _active_language() -> String:
	return _language if _language_explicit else Locale.get_language()


func set_language(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = true
	if is_node_ready():
		_apply_state()


func _apply_state() -> void:
	if _custom_full_screen:
		return
	var active_lang := _active_language()
	_language = active_lang
	var state: StringName = STATES[_state] if _state is int else StringName(_state)
	var showing: StringName = {
		&"empty": &"Empty", &"loading": &"Loading", &"error": &"Error",
		&"disabled": &"Unavailable", &"locked": &"Unavailable",
	}.get(state, &"Content") as StringName
	var copy: Dictionary = {}
	for field: String in _copy_keys:
		copy[field] = Locale.tr_for(active_lang, _copy_keys[field], _copy_params)
	if not _title_overridden:
		_header.title = "" if _framed_content else copy.title
	_header.language = _language
	var sample := _body.get_node_or_null("Content/Sample") as Label if not _content_overridden else null
	if sample:
		sample.text = copy.normal if showing == &"Content" else ""
		sample.language = _language
	for child: Control in _body.get_children():
		child.visible = child.name == showing
		if child is Label:
			child.language = _language
			child.text = copy[state] if child.visible else ""

	var mark = _header.get_node("Mark")
	mark.visible = state in [&"locked", &"new", &"notification", &"loading"]
	if mark.visible:
		mark.set_state(state)
	_close.set_locale(_language)
	var confirm_offline := not _spending_enabled
	_confirm.action_label = Locale.tr_for(active_lang, ACTION_NO_CONNECTION_KEY) if confirm_offline else copy.confirm
	_confirm.currency = _confirm_currency
	_confirm.price = "" if confirm_offline else _confirm_price_text
	# Подпись действия и цена в две строки в слоте L: «Улучшить» не пропадает рядом с числом (QA2 №20).
	_confirm.stack_price = not _confirm.price.is_empty()
	_confirm.disabled_reason = Locale.tr_for(active_lang, ERROR_NO_CONNECTION_KEY) if confirm_offline else "kit.action.temporarily_unavailable"
	_cancel.action_label = copy.cancel
	var buttons := [_confirm] if _actions.visible else []
	if _actions.visible and _show_cancel:
		buttons.append(_cancel)
	if dismissible:
		buttons.append(_close)
	var previous_focus := get_viewport().gui_get_focus_owner()
	_confirm.set_state(&"disabled" if showing != &"Content" or confirm_offline else &"normal")
	_cancel.set_state(&"disabled" if state == &"loading" else &"normal")
	_wire_focus(buttons.filter(func(button: Button) -> bool: return not button.disabled))
	if state == &"focus" or (previous_focus in buttons and previous_focus.disabled):
		var first := _first_action()
		if first != null:
			first.grab_focus()
	_place_panel()


func _wire_focus(buttons: Array) -> void:
	for index in buttons.size():
		var button: Button = buttons[index]
		button.focus_next = button.get_path_to(buttons[(index + 1) % buttons.size()])
		button.focus_previous = button.get_path_to(buttons[posmod(index - 1, buttons.size())])
		button.focus_neighbor_left = button.focus_previous
		button.focus_neighbor_right = button.focus_next
		button.focus_neighbor_top = button.focus_previous
		button.focus_neighbor_bottom = button.focus_next


func _first_action() -> Button:
	if not _actions.visible:
		return _close if dismissible else null
	if _action_danger and _show_cancel and not _cancel.disabled:
		return _cancel
	if not _confirm.disabled:
		return _confirm
	if _show_cancel and not _cancel.disabled:
		return _cancel
	return _close if dismissible else null


## Фокус при открытии скрыт: кромка появляется только после навигации с клавиатуры.
func _focus_on_open() -> void:
	if focus_on_open and is_visible_in_tree():
		var first := _first_action()
		if first != null:
			first.grab_focus(true)


func _apply_geometry() -> void:
	var units := get_theme_constant("units_per_pt", "KitTokens")
	var touch := get_theme_constant("touch_target", "KitTokens")
	var gap := get_theme_constant("small_gap", "KitTokens")
	var sample_height := float(SAMPLE_HEIGHT_PT * units)
	# Поля дают тема и материал плиты: ровный обод S02 или замер эталона на сколотой плите.
	_fields = Vector4(get_theme_constant("field_left", "WindowPanel"), get_theme_constant("field_top", "WindowPanel"),
		get_theme_constant("field_right", "WindowPanel"), get_theme_constant("field_bottom", "WindowPanel"))
	if _fields == Vector4.ZERO:
		_fields = (REFERENCE_FIELDS * sample_height / REFERENCE_HEIGHT).round()
	var rim := _panel.get_theme_stylebox("panel").duplicate() as StyleBoxTexture
	var inset_panel: Panel = $Panel/Inset
	var inset := inset_panel.get_theme_stylebox("panel").duplicate() as StyleBox
	# Шапка начинается от верхнего края плиты: знамя сидит на нём.
	var top := 0.0
	_header.plate_fields = Vector2(_fields.x, _fields.z)
	# R6: видимый край последней кнопки в 16 pt от низа плиты; зона кнопки шире видимого края на small_gap.
	var bottom := maxf(gap, _fields.w - (gap if _actions.visible and not _framed_content else 0))
	rim.draw_center = not hollow
	rim.set_content_margin(SIDE_LEFT, _fields.x)
	rim.set_content_margin(SIDE_RIGHT, _fields.z)
	rim.set_content_margin(SIDE_TOP, top)
	rim.set_content_margin(SIDE_BOTTOM, bottom)
	var rim_width := get_theme_constant("control_gap", "KitTokens")
	if inset is StyleBoxTexture:
		inset.set_expand_margin(SIDE_LEFT, _fields.x - rim_width)
		inset.set_expand_margin(SIDE_RIGHT, _fields.z - rim_width)
		inset.set_expand_margin(SIDE_TOP, top - rim_width)
		inset.set_expand_margin(SIDE_BOTTOM, bottom - rim_width)
	_panel.add_theme_stylebox_override("panel", rim)
	inset_panel.add_theme_stylebox_override("panel", inset)

	_header.get_node("Mark").position = Vector2(-gap, 0)


func _place_panel() -> void:
	if _panel == null:
		return
	if _custom_full_screen:
		_panel.position = Vector2.ZERO
		_panel.size = size
		_shadow.size = size
		return
	var width := size.x if full_screen else Frame.width_pt(size.x / Frame.UNIT) * Frame.UNIT
	var content_width := maxf(0.0, width - _fields.x - _fields.z)
	# Одно подтверждение во всей игре (Р-1): кнопки всегда в ряду «Отмена | Действие»; красная — у необратимого.
	_actions.vertical = false
	_actions.move_child(_cancel, 0)
	Frame.space_buttons(_actions)
	# Рядом стоящие кнопки одной ширины и вместе занимают всё содержимое.
	var columns := 2 if _show_cancel and not _actions.vertical else 1
	for button: Button in [_confirm, _cancel]:
		button.set_frame_width_pt(floori((content_width / Frame.UNIT - Frame.BUTTON_GAP_PT * (columns - 1)) / columns))
	_panel.custom_minimum_size.x = width
	var height := size.y if full_screen else _panel.get_combined_minimum_size().y
	_panel.size = Vector2(width, height)
	_panel.position = Vector2.ZERO
	if not full_screen:
		var top := Frame.PERCH_PT if get_parent() is Container else Frame.WINDOW_TOP_PT
		_panel.position = Vector2(roundf((size.x - width) * 0.5), top * Frame.UNIT)
	_shadow.position = _panel.position
	_shadow.size = _panel.size
	update_minimum_size()


func _get_minimum_size() -> Vector2:
	if _panel == null or full_screen or not get_parent() is Container:
		return Vector2.ZERO
	return Vector2(Frame.WIDTH_PT * Frame.UNIT, _panel.get_combined_minimum_size().y + Frame.PERCH_PT * Frame.UNIT)


## Подпись группы внутри окна (R6): строка 14 pt и линия 1 pt под ней. Группа — «Сила», «Этот путь».
static func group_header(text: String) -> Control:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4 * int(Builder.UNITS_PER_PT))
	var label := Label.new()
	label.theme_type_variation = &"GroupTitle"
	label.text = text
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(label)
	var line := Panel.new()
	line.theme_type_variation = &"GroupLine"
	line.custom_minimum_size.y = float(Builder.UNITS_PER_PT)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(line)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return column
