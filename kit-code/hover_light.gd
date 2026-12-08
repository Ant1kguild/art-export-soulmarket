extends Node
## Наведение и нажатие: один узел в корне экрана обслуживает весь кит.
## Наведение мышью: кнопка под курсором целиком светлеет, размер и место не меняются.
## Нажатие (R10): элемент 80 мс уходит в масштаб 0,96 (кнопка, ячейка) или 0,985 (строка) и яркость 0,92,
## от касания расходится охровый свет 25 % → 0 за 200 мс; отпускание 160 мс через 1,005. Двигается только
## картинка (offset_transform), раскладка не пересчитывается. Прокрутка дальше 8 pt отменяет нажатие.
## Все BaseButton подключаются сами. Строки и прочее без BaseButton зовут `HoverLight.press_down/press_up/press_cancel`.

const PRESS_IN_SECONDS := 0.08
const PRESS_OUT_SECONDS := 0.16
const PRESS_OVERSHOOT := 1.005
const PRESS_DIM := 0.92
const SCALE_BUTTON := 0.96
const SCALE_ROW := 0.985
const GLOW_TEXTURE := preload("res://assets/ui/materials/stone_socket_2x.png")
const GLOW_SECONDS := 0.2
const GLOW_ALPHA := 0.25
const GLOW_COLOR := Color(0.86, 0.66, 0.28)
const CANCEL_DISTANCE_PT := 8.0
const FLASH_SECONDS := 0.25
const GROUP := &"hover_light_press"
const WIRED_META := &"hover_light_wired"
## Метаданные элемента: масштаб нажатия вместо стандартного; `true` в `no_press` отключает отклик.
const SCALE_META := &"press_scale"
const NO_PRESS_META := &"no_press"

## Элемент → {tween, start, scale}
var _pressed: Dictionary = {}

const TINT := Color(1.45, 1.4, 1.28)
## Охра сама светлая: сильный свет выбелил бы её рисунок.
const OCHRE_TINT := Color(1.1, 1.09, 1.06)
const OCHRE_META := &"ochre"
const IN_SECONDS := 0.08
const OUT_SECONDS := 0.14

## Палец курсора не оставляет: после касания наведения нет.
var _mouse := false
## Кнопка и её яркость от 0 до 1. Прозрачная зона нажатия HitTarget зажигает саму плашку.
var _lit: Dictionary = {}


func _ready() -> void:
	add_to_group(GROUP)
	get_tree().node_added.connect(_wire)
	for node: Node in get_tree().root.find_children("*", "BaseButton", true, false):
		_wire(node)


## Нажатие на строку, ячейку или любой Control без BaseButton. `row` — масштаб 0,985 вместо 0,96.
static func press_down(target: Control, global_point: Vector2, row := false) -> void:
	var node := _instance(target)
	if node != null:
		node._begin(target, global_point, SCALE_ROW if row else SCALE_BUTTON)


## Отпускание: возврат за 160 мс через 1,005. Зовётся при нажатии, которое сработало.
static func press_up(target: Control) -> void:
	var node := _instance(target)
	if node != null:
		node._end(target, true)


## Касание ушло в прокрутку или за элемент: вернуть без перелёта.
static func press_cancel(target: Control) -> void:
	var node := _instance(target)
	if node != null:
		node._end(target, false)


## Вспышка охрой на 250 мс: рамка портрета при покупке в строке.
static func flash(target: CanvasItem) -> void:
	if not is_instance_valid(target):
		return
	var tween := target.create_tween()
	var lit := Color(1.35, 1.2, 0.8, target.modulate.a)
	tween.tween_property(target, "modulate", lit, FLASH_SECONDS * 0.4)
	tween.tween_property(target, "modulate", Color(1, 1, 1, target.modulate.a), FLASH_SECONDS * 0.6)


static func _instance(target: Node) -> Node:
	if target == null or not target.is_inside_tree():
		return null
	return target.get_tree().get_first_node_in_group(GROUP)


func _wire(node: Node) -> void:
	if not node is BaseButton or node.has_meta(WIRED_META):
		return
	node.set_meta(WIRED_META, true)
	var button := node as BaseButton
	button.button_down.connect(func() -> void:
		if button.disabled or button.get_meta(NO_PRESS_META, false):
			return
		var visual := _visual(button)
		_begin(visual, get_viewport().get_mouse_position() if _mouse else button.get_global_rect().get_center(), float(button.get_meta(SCALE_META, SCALE_BUTTON))))
	button.button_up.connect(func() -> void:
		_end(_visual(button), true))


func _visual(button: Control) -> Control:
	return button.get_parent_control() if button.name == &"HitTarget" else button


func _begin(target: Control, global_point: Vector2, press_scale: float) -> void:
	if target.get_meta(NO_PRESS_META, false):
		return
	_end(target, false, true)
	if not target.offset_transform_enabled:
		target.offset_transform_enabled = true
	target.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	var tween := create_tween().set_parallel(true)
	var base := target.self_modulate
	tween.tween_property(target, "offset_transform_scale", Vector2.ONE * press_scale, PRESS_IN_SECONDS)
	tween.tween_property(target, "self_modulate", Color(base.r * PRESS_DIM, base.g * PRESS_DIM, base.b * PRESS_DIM, base.a), PRESS_IN_SECONDS)
	_pressed[target] = {"tween": tween, "start": global_point, "scale": press_scale, "base": base}
	_glow(target, global_point)


func _end(target: Control, released: bool, instant := false) -> void:
	if not _pressed.has(target):
		return
	var entry: Dictionary = _pressed[target]
	_pressed.erase(target)
	(entry.tween as Tween).kill()
	if not is_instance_valid(target):
		return
	var base: Color = entry.base
	if instant:
		target.offset_transform_scale = Vector2.ONE
		target.self_modulate = base
		return
	create_tween().tween_property(target, "self_modulate", base, PRESS_OUT_SECONDS)
	var back := create_tween()
	if released:
		back.tween_property(target, "offset_transform_scale", Vector2.ONE * PRESS_OVERSHOOT, PRESS_OUT_SECONDS * 0.5)
	back.tween_property(target, "offset_transform_scale", Vector2.ONE, PRESS_OUT_SECONDS * (0.5 if released else 1.0))


func _glow(target: Control, global_point: Vector2) -> void:
	# Свет — готовая круглая розетка `stone_socket` в охре, без рисования кодом (kit.md, запрет draw_*).
	var glow := TextureRect.new()
	glow.texture = GLOW_TEXTURE
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var radius := minf(target.size.y * 0.5, target.size.x * 0.5)
	var local := target.get_global_transform().affine_inverse() * global_point
	var low := Vector2.ONE * radius * 0.5
	local = local.clamp(low, (target.size - low).max(low))
	glow.size = Vector2.ONE * radius * 2.0
	glow.position = local - Vector2.ONE * radius
	glow.self_modulate = Color(GLOW_COLOR, GLOW_ALPHA)
	target.add_child(glow)
	var tween := glow.create_tween()
	tween.tween_property(glow, "self_modulate:a", 0.0, GLOW_SECONDS)
	tween.tween_callback(glow.queue_free)


func _input(event: InputEvent) -> void:
	_watch_scroll(event)
	if event is InputEventMouse:
		_mouse = event.device != InputEvent.DEVICE_ID_EMULATION
	elif event is InputEventScreenTouch:
		_mouse = false


## Движение дальше 8 pt от места касания — это прокрутка, нажатие отменяется.
func _watch_scroll(event: InputEvent) -> void:
	if _pressed.is_empty():
		return
	var point := Vector2.ZERO
	if event is InputEventMouseMotion:
		point = (event as InputEventMouseMotion).global_position
	elif event is InputEventScreenDrag:
		point = (event as InputEventScreenDrag).position
	else:
		return
	for target: Variant in _pressed.keys():
		if not is_instance_valid(target):
			_pressed.erase(target)
			continue
		var limit := CANCEL_DISTANCE_PT * float(ProjectSettings.get_setting("display/window/stretch/scale", 1.0))
		if point.distance_to(_pressed[target].start) > limit * 2.0:
			_end(target, false)


func _process(delta: float) -> void:
	var target := _hovered_button()
	if target != null and not _lit.has(target):
		_lit[target] = 0.0
	for button: Variant in _lit.keys():
		if not is_instance_valid(button):
			_lit.erase(button)
			continue
		var on: bool = button == target
		var share := move_toward(_lit[button], float(on), delta / (IN_SECONDS if on else OUT_SECONDS))
		_lit[button] = share
		var light := Color.WHITE.lerp(OCHRE_TINT if _is_ochre(button) else TINT, share)
		button.modulate = Color(light.r, light.g, light.b, button.modulate.a)
		if share == 0.0 and not on:
			_lit.erase(button)


func _hovered_button() -> Control:
	if not _mouse:
		return null
	var button := get_viewport().gui_get_hovered_control() as BaseButton
	if button == null or button.disabled or button.is_pressed():
		return null
	return button.get_parent_control() if button.name == &"HitTarget" else button


func _is_ochre(button: Control) -> bool:
	return button.get_meta(OCHRE_META, false) or button.theme_type_variation == &"PrimaryButton"
