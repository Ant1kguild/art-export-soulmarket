extends Control

signal pressed
signal long_pressed

const Builder = preload("res://ui/theme/soulmarked_theme.gd")
const Marks := preload("res://ui/kit/state_marks.gd")
const PALM := preload("res://assets/ui/materials/skill_seal/palm_2x.png")
const GRAY_PALM := preload("res://assets/ui/materials/skill_seal/palm_gray_2x.png")
const STATES := [&"calm", &"boss_pulse", &"none_ready"]
const SIZE_PT := 56
const PULSE_SIZE_PT := 68
const LONG_PRESS_SECONDS := 0.6
const LONG_PRESS_DRAG_SLOP_PT := 8
# Девять позиций каталога помимо «Возвращения», GDD 01 §8 и 12 П-6/7.
const MAX_COUNT := 9
const PULSE := &"pulse"

var _state := &"calm"
var _count := 1
var _cooldown_progress := 0.0
var _hold_timer: Timer = null
var _hold_active := false
var _hold_touch := -1
var _hold_mouse := false
var _hold_origin := Vector2.ZERO
var _long_press_fired := false
var _suppress_press := false

@onready var _surface: TextureRect = $Surface
@onready var _icon: TextureRect = $Icon
@onready var _counter: Marks = $CounterBadge
@onready var _ring: TextureProgressBar = $Ring
@onready var _pulse: TextureRect = $PulseLayer
@onready var _animation: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	_hold_timer = Timer.new()
	_hold_timer.wait_time = LONG_PRESS_SECONDS
	_hold_timer.one_shot = true
	add_child(_hold_timer)
	_hold_timer.timeout.connect(_on_long_press_timeout)
	$HitTarget.gui_input.connect(_on_hold_input)
	$HitTarget.pressed.connect(_request_pressed)
	_counter.count = _count
	_ring.value = _cooldown_progress
	_show_state()


func _request_pressed() -> void:
	if _long_press_fired or _suppress_press:
		_long_press_fired = false
		_suppress_press = false
		return
	pressed.emit()


func _on_hold_input(event: InputEvent) -> void:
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


func clear_long_press_flags() -> void:
	_long_press_fired = false
	_suppress_press = false


func cancel_long_press(suppress := true) -> void:
	if _hold_active and suppress:
		_suppress_press = true
	_finish_long_press()


func _on_long_press_timeout() -> void:
	if not _hold_active:
		return
	_long_press_fired = true
	_suppress_press = true
	long_pressed.emit()


func _notification(what: int) -> void:
	if what != NOTIFICATION_VISIBILITY_CHANGED or _hold_timer == null:
		return
	if not is_visible_in_tree():
		cancel_long_press()
	elif not _hold_active:
		_long_press_fired = false
		_suppress_press = false


func _get_minimum_size() -> Vector2:
	var side := PULSE_SIZE_PT if _state == &"boss_pulse" else SIZE_PT
	return Vector2.ONE * side * Builder.UNITS_PER_PT


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func get_state() -> StringName:
	return _state


func set_state(state: StringName) -> bool:
	if state not in STATES:
		return false
	if state != _state:
		_state = state
		update_minimum_size()
		if is_node_ready():
			_show_state()
	return true


func set_count(value: int) -> void:
	_count = clampi(value, 0, MAX_COUNT)
	if is_node_ready():
		_counter.count = _count


func set_cooldown_progress(value: float) -> void:
	_cooldown_progress = clampf(value, 0.0, 1.0)
	if is_node_ready():
		_ring.value = _cooldown_progress


func set_pulse_time(seconds: float) -> void:
	if not is_node_ready() or _state != &"boss_pulse":
		return
	var duration := _animation.get_animation(PULSE).length
	_animation.pause()
	_animation.seek(fposmod(seconds, duration), true)


func _show_state() -> void:
	var is_boss := _state == &"boss_pulse"
	var is_empty := _state == &"none_ready"
	_counter.visible = _state == &"calm"
	_ring.visible = is_empty
	_pulse.visible = is_boss
	# Светлый обруч растра пульса ниже центра квадрата из-за языков огня.
	var center_y := size.y * 0.5 + (9.0 if is_boss else 0.0)
	_surface.position.y = center_y - _surface.size.y * 0.5
	_surface.scale = Vector2.ONE * (0.94 if is_boss else 1.0)
	_icon.position.y = center_y - ceilf(_icon.size.y * 0.5)
	var gold := get_theme_color("accent_gold", Builder.TOKEN_TYPE)
	_surface.self_modulate = Color.WHITE.lerp(gold, 0.55) if is_boss else Color.WHITE
	_icon.texture = GRAY_PALM if is_empty else PALM
	_icon.self_modulate = get_theme_color("text_disabled", Builder.TOKEN_TYPE) if is_empty else Color.WHITE
	if is_boss:
		_icon.self_modulate = Color.WHITE.lerp(gold, 0.24)
		_animation.play(PULSE)
		_animation.advance(0.0)
	else:
		_animation.stop()
