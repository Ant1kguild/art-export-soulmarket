extends Button

signal skill_requested(id: StringName)
signal long_pressed(id: StringName)
signal details_requested(id: StringName)

const Builder = preload("res://ui/theme/soulmarked_theme.gd")
const SkillTip := preload("res://ui/kit/skill_tip.gd")
const STATES := [&"normal", &"selected", &"disabled", &"hover", &"pressed", &"focus", &"loading", &"locked", &"empty"]
const SIDE_PT := 56
const ACTIVE_SIDE_PT := 48
const LONG_PRESS_SECONDS := 0.6
const LONG_PRESS_DRAG_SLOP_PT := 8

const PALM := preload("res://assets/ui/materials/skill_seal/palm_2x.png")
const GRAY_PALM := preload("res://assets/ui/materials/skill_seal/palm_gray_2x.png")
const GRAYSCALE := preload("res://ui/theme/disabled_button_icon.gdshader")
const StateMarks := preload("res://ui/kit/state_marks.gd")
const RingClock := preload("res://ui/kit/ring_clock.gd")
## Состояния умения (Св-82): доступно — охряная кромка с пульсом 2 с, применено — вспышка и волна 0,25 с,
## действует — убывающее золотое кольцо, перезарядка — накапливающееся серое, недоступно — замок.
const PULSE_SECONDS := 2.0
const FLASH_SECONDS := 0.25
const FLASH_COLOR := Color("#F2E8A0")
const RING_INSET := 0.115
const OCHRE := Color("#E0A83C")
const GOLD_RING := Color("#F0C45A")
## Перезарядка — серо-синее кольцо: ясно отличается от золотого «действует» и по цвету, и по направлению (№39).
const GRAY_RING := Color("#7F97AD")
const RING_WIDTH_PT := 3.0

## Печать в справочнике: один размер во всех состояниях, подпись таймера в соседнем слоте.
@export var display_only := false
static var _gray_material: ShaderMaterial

var _glyph: Texture2D
var _state: StringName = &"empty"
var _id: StringName
var _language := "ru"
var _timing := Vector2i(-1, -1)
var _progress := 0.0
var _held := false
var _hold_timer: Timer = null
var _hold_active := false
var _hold_touch := -1
var _hold_mouse := false
var _hold_origin := Vector2.ZERO
var _long_press_fired := false
var _suppress_press := false
var _clock := RingClock.new()
var _fx: Control
var _remaining_back: Panel
var _flash_left := 0.0
var _rim_style: StyleBoxFlat

@onready var _art: Control = $Art
@onready var _icon: TextureRect = $Art/Icon
@onready var _ring: TextureProgressBar = $Art/Progress
@onready var _remaining: Label = $Art/Remaining
@onready var _target: TextureRect = $Art/Target
@onready var _focus: Panel = $FocusEdge
@onready var _loading: Control = $Loading
@onready var _lock: Control = $Art/Lock


func _ready() -> void:
	_hold_timer = Timer.new()
	_hold_timer.wait_time = LONG_PRESS_SECONDS
	_hold_timer.one_shot = true
	add_child(_hold_timer)
	_hold_timer.timeout.connect(_on_long_press_timeout)
	gui_input.connect(_on_hold_input)
	if _gray_material == null:
		_gray_material = ShaderMaterial.new()
		_gray_material.shader = GRAYSCALE
	if display_only:
		focus_mode = Control.FOCUS_NONE
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	_focus.add_theme_stylebox_override("panel", get_theme_stylebox("focus", &"SecondaryButton"))
	_ring.share($Art/Progress/InnerRim)
	_make_effects()
	resized.connect(_refresh)
	pressed.connect(_request_skill)
	mouse_entered.connect(_refresh)
	mouse_exited.connect(_refresh)
	focus_entered.connect(_refresh)
	focus_exited.connect(_refresh)
	button_down.connect(_set_held.bind(true))
	button_up.connect(_set_held.bind(false))
	_refresh()


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func get_state() -> StringName:
	return _state


func set_state(state: StringName) -> bool:
	if state not in STATES:
		return false
	var previous := _state
	_state = state
	# Применение: из «доступно» в «действует» или в перезарядку. Из пустого и закрытого вспышки нет.
	if is_node_ready() and not display_only and previous in [&"normal", &"hover", &"pressed", &"focus"] \
			and (state == &"selected" or (state == &"disabled" and not _remaining.text.is_empty())):
		_flash_left = FLASH_SECONDS
	_refresh()
	return true


func set_skill(skill: Dictionary, language: String) -> void:
	_id = StringName(skill.get("id", ""))
	_glyph = skill.get("icon")
	_target.texture = skill.get("target")
	accessibility_name = skill.get(language, String(_id))
	tooltip_text = accessibility_name
	_language = language
	_timing = Vector2i(int(skill.get("duration_s", -1)), int(skill.get("cooldown_s", -1)))
	_remaining.language = language
	_remaining.text = skill.get(language + "_time", skill.get("remaining", ""))
	_progress = clampf(skill.get("progress", 0.0), 0.0, 1.0)
	var state: StringName = skill.get("state", &"empty")
	_update_clock(state, skill)
	set_state(state)


## Вместо голого имени — карточка с описанием. Долгое нажатие на телефоне открывает окно навыков.
func _make_custom_tooltip(_for_text: String) -> Object:
	# Закрытое умение карточку не показывает (R2): условие читается из плашки закрытого и подписи.
	if _id.is_empty() or _state == &"locked" or SkillTip.describe(String(_id), _language).is_empty():
		return null
	var tip := SkillTip.new()
	tip.theme = load("res://ui/theme/soulmarked.tres")
	tip.show_skill(String(_id), _language, _glyph, _timing.x, _timing.y, _state == &"locked")
	tip.ready.connect(tip.place_above.bind(self), CONNECT_DEFERRED)
	return tip


func _set_held(held: bool) -> void:
	_held = held
	_refresh()


func _request_skill() -> void:
	# Отпускание после удержания не должно одновременно запускать навык.
	if _long_press_fired or _suppress_press:
		_long_press_fired = false
		_suppress_press = false
		return
	if not _id.is_empty() and _state in [&"normal", &"hover", &"pressed", &"focus"]:
		skill_requested.emit(_id)
	elif not _id.is_empty() and _state == &"locked":
		details_requested.emit(_id)


func _on_hold_input(event: InputEvent) -> void:
	if display_only or _id.is_empty() or _state == &"empty":
		return
	if event is InputEventScreenTouch:
		if _hold_mouse:
			return
		if event.pressed and _hold_touch < 0:
			_hold_touch = event.index
			_hold_origin = event.position
			_begin_long_press()
		elif not event.pressed and event.index == _hold_touch:
			_finish_long_press()
	elif event is InputEventScreenDrag and event.index == _hold_touch:
		if event.position.distance_to(_hold_origin) > LONG_PRESS_DRAG_SLOP_PT * Builder.UNITS_PER_PT:
			cancel_long_press()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if _hold_touch >= 0:
			return
		if event.pressed and not _hold_mouse:
			_hold_mouse = true
			_hold_origin = event.position
			_begin_long_press()
		elif not event.pressed and _hold_mouse:
			_finish_long_press()
	elif event is InputEventMouseMotion and _hold_mouse \
			and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		if event.position.distance_to(_hold_origin) > LONG_PRESS_DRAG_SLOP_PT * Builder.UNITS_PER_PT:
			cancel_long_press()


func _begin_long_press() -> void:
	if _hold_active or not is_node_ready():
		return
	_hold_active = true
	_long_press_fired = false
	_suppress_press = false
	_hold_timer.start()


func _finish_long_press() -> void:
	_hold_active = false
	_hold_touch = -1
	_hold_mouse = false
	if _hold_timer != null:
		_hold_timer.stop()


## Вызывается панелью после обработки отпускания, даже если его приняло модальное окно.
func clear_long_press_flags() -> void:
	_long_press_fired = false
	_suppress_press = false


## Прокрутка отменяет только текущий жест; следующий короткий контакт работает обычно.
func cancel_long_press(suppress := true) -> void:
	if _hold_active and suppress:
		_suppress_press = true
	_finish_long_press()
	_held = false
	_refresh()


func _on_long_press_timeout() -> void:
	if not _hold_active or _id.is_empty():
		return
	_long_press_fired = true
	_suppress_press = true
	_held = false
	_refresh()
	long_pressed.emit(_id)


func _notification(what: int) -> void:
	if what != NOTIFICATION_VISIBILITY_CHANGED or _hold_timer == null:
		return
	# Закрытая панель не тратит кадры на кольцо и кромку.
	set_process(_needs_process())
	if not is_visible_in_tree():
		cancel_long_press()
	elif not _hold_active:
		# Если окно закрыло панель до отпускания, старый жест не блокирует клавиатуру.
		_long_press_fired = false
		_suppress_press = false


func _refresh() -> void:
	if not is_node_ready():
		return
	var active := _state == &"selected"
	var locked := _state == &"locked"
	var cooling := _state == &"disabled" or locked
	var empty := _state == &"empty"
	var loading := _state == &"loading"
	var actionable := _state in [&"normal", &"hover", &"pressed", &"focus"]
	# Размер клетки постоянен в любом состоянии (Св-82): сжатие 56 → 48 при применении убрано.
	var side := float(ACTIVE_SIDE_PT if display_only else SIDE_PT) * Builder.UNITS_PER_PT
	custom_minimum_size = Vector2.ONE * side
	var shift := float(Builder.PRESS_SHIFT_PT * Builder.UNITS_PER_PT) if actionable and (_held or _state == &"pressed") else 0.0
	_art.position = ((size - Vector2.ONE * side) * 0.5).round() + Vector2(0, shift)
	_art.size = Vector2.ONE * side
	var gold := get_theme_color("accent_gold", Builder.TOKEN_TYPE)
	var shadow := get_theme_color("surface_2", Builder.TOKEN_TYPE)
	$Art/Socket.self_modulate = shadow if empty else Color.WHITE
	_icon.visible = not empty and not loading
	_icon.texture = GRAY_PALM if cooling and display_only and _glyph == PALM else _glyph
	# Рисунок не темнеет и не уходит при применении: состояние читается по кольцу и кромке.
	_icon.self_modulate = shadow.lightened(0.12) if cooling and display_only else Color.WHITE
	_icon.material = _gray_material if display_only and cooling else null
	# Закрытое выглядит одинаково (R1): серый рисунок яркостью 0,55 и жетон в углу.
	if locked:
		StateMarks.apply_locked_look(_icon, true)
	if actionable and _state == &"hover":
		_icon.self_modulate = Color.WHITE.lerp(gold, 0.35)
	var glyph_ratio := 0.55 if display_only and (active or cooling) else 0.58
	_icon.size = Vector2.ONE * side * glyph_ratio
	_icon.position = (_art.size - _icon.size) * 0.5
	_ring.position = Vector2.ONE * side * 0.075
	_ring.scale = Vector2.ONE * side * 0.85 / _ring.size.x
	_ring.value = _display_progress()
	_ring.modulate = Color.WHITE.lerp(gold, 0.7) if active else GRAY_RING
	# Справочник рисует кольцо текстурой; боевая клетка — дугой в слое эффектов (плавно по времени, без шагов).
	_ring.visible = display_only and (active or (cooling and _progress > 0.0))
	# Остаток действия показан на самой ячейке (R4): число под рисунком, как у отката.
	_remaining.visible = not display_only and (cooling or active) and not _remaining.text.is_empty()
	if not display_only:
		# Остаток — на тёмной подложке у нижней кромки: рисунок по центру остаётся на месте.
		_remaining.anchor_top = 0.72
		_remaining.anchor_bottom = 0.98
		_remaining_back.visible = _remaining.visible
		_remaining_back.size = Vector2(side * 0.74, side * 0.26)
		_remaining_back.position = Vector2(side * 0.13, side * 0.72)
	_fx.size = _art.size
	_fx.queue_redraw()
	set_process(_needs_process())
	accessibility_description = _remaining.text if cooling or active else ""
	_target.visible = actionable and _target.texture != null
	_focus.visible = not empty and (has_focus(true) or _state == &"focus")
	_loading.visible = loading
	_lock.visible = locked
	disabled = display_only or not (actionable or locked)


## Эффекты клетки лежат поверх рисунка одним слоем: кромка «доступно», вспышка и волна «применено».
func _make_effects() -> void:
	_remaining_back = Panel.new()
	_remaining_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := StyleBoxFlat.new()
	back.bg_color = Color("#0A1114", 0.72)
	back.set_corner_radius_all(int(6 * Builder.UNITS_PER_PT))
	_remaining_back.add_theme_stylebox_override("panel", back)
	_remaining_back.visible = false
	_art.add_child(_remaining_back)
	_art.move_child(_remaining_back, _remaining.get_index())
	_rim_style = StyleBoxFlat.new()
	_rim_style.bg_color = Color(0, 0, 0, 0)
	_rim_style.set_border_width_all(int(2 * Builder.UNITS_PER_PT))
	_fx = Control.new()
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.draw.connect(_draw_effects)
	_art.add_child(_fx)
	_art.move_child(_fx, _remaining_back.get_index())
	set_process(false)


func _needs_process() -> bool:
	return is_node_ready() and not display_only and is_visible_in_tree() and (
		_flash_left > 0.0 or _clock.is_running()
		or _state in [&"normal", &"hover", &"focus"] and not _id.is_empty())


func _process(delta: float) -> void:
	_flash_left = maxf(0.0, _flash_left - delta)
	if _clock.is_running():
		_ring.value = _display_progress()
	_fx.queue_redraw()
	if not _needs_process():
		set_process(false)


## Доля кольца сейчас: между целыми секундами сервера идёт по часам, без часов — как передали.
func _display_progress() -> float:
	return _clock.at(Time.get_ticks_msec()) if _clock.is_running() else _progress


## Скорость кольца: действует — убывает за длительность, перезарядка — копится за откат (в долях в секунду).
func _update_clock(state: StringName, skill: Dictionary) -> void:
	var duration := float(skill.get("duration_s", -1))
	var cooldown := float(skill.get("cooldown_s", -1))
	if state == &"selected" and duration > 0.0 and skill.has("progress"):
		_clock.set_target(_progress, -1.0 / duration, Time.get_ticks_msec())
	elif state == &"disabled" and cooldown > 0.0 and skill.has("progress") and not str(skill.get(_language + "_time", skill.get("remaining", ""))).is_empty():
		_clock.set_target(_progress, 1.0 / cooldown, Time.get_ticks_msec())
	else:
		_clock.reset()


func _draw_effects() -> void:
	var side := _fx.size.x
	if side <= 0.0 or display_only:
		return
	var center := _fx.size * 0.5
	var gold := OCHRE
	if _state in [&"normal", &"hover", &"focus"] and not _id.is_empty():
		# Охряная кромка: яркость плавно ходит 0,45–1,0 за 2 с.
		var phase := 0.5 - 0.5 * cos(TAU * fmod(Time.get_ticks_msec() / 1000.0, PULSE_SECONDS) / PULSE_SECONDS)
		_rim_style.border_color = Color(gold.r, gold.g, gold.b, lerpf(0.45, 1.0, phase))
		_rim_style.set_corner_radius_all(int(side * 0.5))
		_fx.draw_style_box(_rim_style, Rect2(Vector2.ZERO, _fx.size))
	var active := _state == &"selected"
	var cooling := _state == &"disabled" and not _remaining.text.is_empty()
	if active or cooling:
		# Кольцо остатка: действует — убывающее золотое, перезарядка — накапливающееся серое.
		var radius := side * 0.5 - side * RING_INSET
		var width := RING_WIDTH_PT * Builder.UNITS_PER_PT
		_fx.draw_arc(center, radius, 0.0, TAU, 64, Color(0, 0, 0, 0.45), width, true)
		var value := _display_progress()
		if value > 0.0:
			var color := GOLD_RING if active else GRAY_RING
			_fx.draw_arc(center, radius, -PI * 0.5, -PI * 0.5 + TAU * value, 64, color, width, true)
	if _flash_left > 0.0:
		var t := 1.0 - _flash_left / FLASH_SECONDS
		_fx.draw_circle(center, side * 0.5, Color(FLASH_COLOR.r, FLASH_COLOR.g, FLASH_COLOR.b, 0.6 * (1.0 - t)))
		_fx.draw_arc(center, side * 0.5 * lerpf(1.0, 1.35, t), 0.0, TAU, 48,
			Color(FLASH_COLOR.r, FLASH_COLOR.g, FLASH_COLOR.b, 0.85 * (1.0 - t)), 2.0 * Builder.UNITS_PER_PT, true)
