extends PanelContainer
## Справочная подсказка кита (К3): плита `slate_slab_dark`, 12 pt Regular, до 3 строк, ширина не больше 300 pt, без стрелки.
## Только сведения, которых нет на экране: условие, источник, точное число. Подсказка не равна подписи, числу
## или доступному имени элемента (`bind` такой текст отбрасывает).
## Мышь: показ через 0,5 с наведения, скрытие при уходе. Тач (касание = наведение + нажатие): показ после удержания 0,5 с.
## Место считает `Frame.tip_rect`: внутри рамы окна, не над нажимаемым и не над шапкой. Закрытое место
## объясняет `locked_hint`, а не `tip`.

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const Frame := preload("res://ui/kit/window_frame.gd")

const DELAY_SECONDS := 0.5
## Клавиатура: фокус держится 1 с.
const FOCUS_DELAY_SECONDS := 1.0
const MAX_WIDTH_PT := 300.0
const META := &"kit_tip_text"
const HOST_NAME := "KitTip"

var _label: Label
var _timer: Timer
var _target: Control
var _by_touch := false
var _muted: BaseButton
var _muted_was_disabled := false
var _themed := false


## Привязать подсказку к элементу. Пустой текст и повтор видимого текста подсказку снимают.
## `visible_texts` — строки, которые элемент уже показывает.
static func bind(target: Control, text: String, visible_texts: Array = [], name_is_new := false) -> void:
	target.tooltip_text = ""
	var clean := text.strip_edges()
	var duplicate := clean.is_empty() or (clean == target.accessibility_name.strip_edges() and not name_is_new) \
		or clean in visible_texts or clean == _own_text(target)
	if duplicate:
		target.remove_meta(META)
		return
	target.set_meta(META, clean)
	if target.has_meta(&"kit_tip_wired"):
		return
	target.set_meta(&"kit_tip_wired", true)
	target.set_meta(&"kit_tip_born", Engine.get_process_frames())
	if target.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		target.mouse_filter = Control.MOUSE_FILTER_PASS
	target.gui_input.connect(_on_gui_input.bind(target))
	target.mouse_entered.connect(_on_enter.bind(target))
	target.mouse_exited.connect(_on_leave.bind(target))
	target.focus_entered.connect(_arm.bind(target, false, FOCUS_DELAY_SECONDS))
	target.focus_exited.connect(_on_leave.bind(target))
	target.visibility_changed.connect(_on_leave.bind(target))


static func _own_text(target: Control) -> String:
	if target is Label:
		return (target as Label).text.strip_edges()
	if target is BaseButton and "text" in target:
		return String(target.get("text")).strip_edges()
	return ""


static func _host(target: Control) -> Node:
	var root: Node = target.get_tree().current_scene if target.get_tree() != null else null
	return root if root != null else target.get_tree().root


## Касание: только долгое нажатие 0,5 с. Обычный тап подсказку не открывает; при удержании действие не срабатывает.
static func _on_gui_input(event: InputEvent, target: Control) -> void:
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var touch := event.device == InputEvent.DEVICE_ID_EMULATION or DisplayServer.is_touchscreen_available()
	if not touch:
		return
	if event.pressed:
		_arm(target, true)
	else:
		_on_leave(target)


static func _on_enter(target: Control) -> void:
	# Касание само даёт «наведение»: на сенсорном экране подсказку открывает только удержание.
	if DisplayServer.is_touchscreen_available():
		return
	_arm(target, false)


static func _arm(target: Control, by_touch: bool, delay := DELAY_SECONDS) -> void:
	if not target.is_inside_tree() or not target.has_meta(META):
		return
	# Мышь, стоявшая в углу при запуске, подсказку не открывает (журнал Chrome 30.11.2026).
	if Engine.get_process_frames() - int(target.get_meta(&"kit_tip_born", -100)) < 5:
		return
	var host := _host(target)
	var tip := host.get_node_or_null(HOST_NAME) as Node
	if tip == null:
		tip = (load("res://ui/kit/tip.gd") as GDScript).new()
		tip.name = HOST_NAME
		host.add_child(tip)
	tip.call("arm", target, by_touch, delay)


static func _on_leave(target: Control) -> void:
	if not target.is_inside_tree():
		return
	var tip := _host(target).get_node_or_null(HOST_NAME)
	if tip != null:
		tip.call("disarm", target)


func _init() -> void:
	top_level = true
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 100


func _ready() -> void:
	theme_type_variation = &"KitTip"
	_label = Label.new()
	_label.theme_type_variation = &"Caption"
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.max_lines_visible = 3
	_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_show)
	add_child(_timer)


func arm(target: Control, by_touch := false, delay := DELAY_SECONDS) -> void:
	_restore_press()
	_target = target
	_by_touch = by_touch
	_timer.start(delay)


func disarm(target: Control) -> void:
	if _target != target:
		return
	_timer.stop()
	_target = null
	visible = false
	# Кнопка снова принимает нажатие после отпускания.
	_restore_press.call_deferred()


func _restore_press() -> void:
	if _muted != null and is_instance_valid(_muted):
		_muted.disabled = _muted_was_disabled
	_muted = null


## Удержание показало подсказку: отпускание не должно нажимать кнопку.
func _mute_press(target: Control) -> void:
	if target is BaseButton and not (target as BaseButton).disabled:
		_muted = target
		_muted_was_disabled = false
		(target as BaseButton).disabled = true


func _show() -> void:
	if _target == null or not is_instance_valid(_target) or not _target.is_visible_in_tree():
		return
	# Текст подсказки могли снять (перерисовка окна) между наведением и показом: без него показывать нечего.
	if not _target.has_meta(META):
		return
	var units := float(Builder.UNITS_PER_PT)
	var canvas := get_viewport().get_visible_rect().size
	var scale := _target.get_global_transform_with_canvas().get_scale().x
	var gap := Frame.TIP_GAP_PT * units * scale
	_label.text = String(_target.get_meta(META))
	var font := _label.get_theme_font("font", &"Caption")
	var text_width := ceilf(font.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _label.get_theme_font_size("font_size", &"Caption")).x)
	_label.custom_minimum_size.x = minf(MAX_WIDTH_PT * units, text_width + 2.0)
	_label.size.x = 0.0
	reset_size()
	# Первый показ в сессии: тема плиты и подписи применяется после первого кадра, и размер, снятый сразу,
	# раздут вдвое-втрое (приёмка S08, круг 4). Плита прячется, ждёт кадр и считает место по настоящему размеру.
	if not _themed:
		visible = true
		modulate.a = 0.0
		await get_tree().process_frame
		modulate.a = 1.0
		_themed = true
		if _target == null or not is_instance_valid(_target) or not _target.is_visible_in_tree():
			visible = false
			return
		_label.size.x = 0.0
		reset_size()
	var bounds := _bounds(canvas)
	var anchor := _target.get_global_rect()
	var spot := Frame.tip_rect(anchor, size, bounds, _header(bounds), _pressables(_target), gap)
	position = spot.position
	visible = true
	if _by_touch:
		_mute_press(_target)


## Рама окна: плита окна кита (`KitWindow` ставит группу `kit_window`), иначе весь вид.
func _window_of(node: Node) -> Control:
	while node != null:
		if node is Control and node.is_in_group(&"kit_window"):
			return node as Control
		node = node.get_parent()
	return null


func _bounds(canvas: Vector2) -> Rect2:
	var window := _window_of(_target)
	if window != null:
		var plate := window.get_node_or_null("Panel") as Control
		return (plate if plate != null else window).get_global_rect()
	return Rect2(Vector2.ZERO, canvas)


func _header(_bounds_rect: Rect2) -> Rect2:
	var window := _window_of(_target)
	if window != null and window.has_method("get_header"):
		return (window.call("get_header") as Control).get_global_rect()
	return Rect2()


## Нажимаемое в той же раме: все видимые кнопки окна (или экрана, если окна нет).
func _pressables(target: Control) -> Array:
	var found: Array = []
	var scope: Node = _window_of(target)
	if scope == null:
		scope = get_parent()
	for child in scope.find_children("*", "BaseButton", true, false):
		var button := child as BaseButton
		if button != target and button.is_visible_in_tree():
			found.append(button.get_global_rect())
	# Подписи с текстом тоже заняты: подсказка не ложится на текст окна (приёмка S08, окна алтаря и вскрытия).
	for child in scope.find_children("*", "Label", true, false):
		var label := child as Label
		if label.is_visible_in_tree() and not label.text.is_empty() and not target.is_ancestor_of(label) \
				and label != _label_of_tip():
			found.append(label.get_global_rect())
	return found


func _label_of_tip() -> Label:
	return _label
