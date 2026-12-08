extends HBoxContainer

const Builder = preload("res://ui/theme/soulmarked_theme.gd")
const DEFAULT_BASE_PT := 24.0
const COUNTER_PT := 20.0
## Жетон закрытого (R1, Св-75): тёмный круг 22 pt и рисованный замок 14 pt цвета `text_secondary`, одинаковый у всех элементов.
const LOCK_BADGE_PT := 22.0
const LOCK_GLYPH_PT := 14.0
## Закрытый рисунок: серый шейдер и яркость 0,55; подпись рядом не тускнеет.
const LOCKED_BRIGHTNESS := 0.55
const LOCKED_SHADER := preload("res://ui/theme/disabled_button_icon.gdshader")
## Прежнее имя знака: сцены с `mark = &"Lock"` получают жетон.
const LEGACY_LOCK := &"Lock"
const GLYPH_RATIO := {&"LockBadge": LOCK_GLYPH_PT / LOCK_BADGE_PT, &"NewDiamond": 0.84, &"LoadingRing": 0.87}
const COUNTER_SIDE_PADDING_RATIO := 0.28
const MARK_BY_STATE := {
	&"locked": &"LockBadge", &"new": &"NewDiamond",
	&"notification": &"CounterBadge", &"loading": &"LoadingRing",
}
const MARK_RATIO := {
	&"LockBadge": LOCK_BADGE_PT / DEFAULT_BASE_PT, &"NewDiamond": 8.0 / DEFAULT_BASE_PT,
	&"CounterBadge": COUNTER_PT / DEFAULT_BASE_PT, &"LoadingRing": 1.0,
}

## QA2 К6, И-2: кольцо ожидания крутится (0,9 с на оборот), у «меньше движения» дышит; видно после 0,3 с ожидания.
const RING_TURN_S := 0.9
const RING_DELAY_S := 0.3
const RING_PULSE_S := 1.4
## Кольцо показывается не сразу: короткое ожидание не мигает. 0 — сразу (лист кита).
var ring_delay_s := RING_DELAY_S
static var _reduce_motion := -1
var _ring_started_ms := 0

@export_range(0, 96, 0.5, "or_greater", "suffix:pt") var mark_size: float = DEFAULT_BASE_PT:
	set = set_mark_size

@export_range(0, 99, 1, "or_greater") var count: int = 1:
	set(value):
		count = maxi(0, value)
		if is_node_ready():
			_apply_counter()

@export var mark: StringName = &"":
	set(value):
		if value == LEGACY_LOCK:
			value = &"LockBadge"
		if value.is_empty() or MARK_RATIO.has(value):
			mark = value
			if is_node_ready():
				_apply_visibility()

@onready var _label: Label = $CounterBadge/Count


func _ready() -> void:
	_apply_theme()
	_apply_visibility()


## «Меньше движения» берётся из настройки устройства: Web — prefers-reduced-motion.
static func reduce_motion() -> bool:
	if _reduce_motion < 0:
		_reduce_motion = 0
		if OS.has_feature("web"):
			var found: Variant = JavaScriptBridge.eval("window.matchMedia('(prefers-reduced-motion: reduce)').matches", true)
			_reduce_motion = 1 if found == true else 0
	return _reduce_motion == 1


func _process(_delta: float) -> void:
	var slot := get_node(NodePath("LoadingRing")) as Control
	var glyph := slot.get_node("Glyph") as TextureRect
	var elapsed := float(Time.get_ticks_msec() - _ring_started_ms) / 1000.0
	var shown := elapsed >= ring_delay_s
	var tint := glyph.self_modulate
	tint.a = 1.0 if shown else 0.0
	glyph.pivot_offset = glyph.size * 0.5
	if reduce_motion():
		glyph.rotation = 0.0
		if shown:
			tint.a = 0.55 + 0.45 * (0.5 + 0.5 * sin(TAU * (elapsed - ring_delay_s) / RING_PULSE_S))
	else:
		glyph.rotation = TAU * fmod(maxf(0.0, elapsed - ring_delay_s) / RING_TURN_S, 1.0) if shown else 0.0
	glyph.self_modulate = tint


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and is_node_ready():
		_apply_theme()


func set_state(state: StringName) -> bool:
	if not MARK_BY_STATE.has(state):
		return false
	mark = MARK_BY_STATE[state]
	return true


func set_mark_size(value: float) -> void:
	mark_size = maxf(0.0, value)
	if is_node_ready():
		_apply_size()


func get_mark_size_pt(mark_name: StringName) -> float:
	# Жетон закрытого не зависит от mark_size: 22 pt везде.
	if mark_name == &"LockBadge":
		return LOCK_BADGE_PT
	var base := maxf(1.0, mark_size) if mark_size > 0.0 else DEFAULT_BASE_PT
	return base * float(MARK_RATIO[mark_name])


func get_marks() -> PackedStringArray:
	return PackedStringArray(MARK_RATIO.keys())


## Закрытое выглядит одинаково (R1): серый рисунок яркостью 0,55 и жетон `LockBadge` в правом нижнем углу.
## `apply_locked_look(item, true)` вешает шейдер и яркость на сам рисунок, `false` возвращает прежний вид.
## Подписи рядом не трогать.
static var _locked_material: ShaderMaterial


static func locked_material() -> ShaderMaterial:
	if _locked_material == null:
		_locked_material = ShaderMaterial.new()
		_locked_material.shader = LOCKED_SHADER
	return _locked_material


static func apply_locked_look(item: CanvasItem, locked: bool, base_modulate: Color = Color.WHITE) -> void:
	item.material = locked_material() if locked else null
	item.self_modulate = Color(base_modulate.r * LOCKED_BRIGHTNESS, base_modulate.g * LOCKED_BRIGHTNESS,
		base_modulate.b * LOCKED_BRIGHTNESS, base_modulate.a) if locked else base_modulate


## Ставит жетон в правый нижний угол `anchor` (рисунок элемента). Жетон — потомок `anchor`, его размер 22 pt.
## `inset_pt` — отступ от края; по умолчанию жетон лежит на самом углу.
static func place_lock_badge(badge: Control, anchor_size: Vector2, units: float, inset_pt: float = 0.0) -> void:
	var side := LOCK_BADGE_PT * units
	badge.position = anchor_size - Vector2.ONE * (side + inset_pt * units)
	badge.size = Vector2.ONE * side


func _apply_theme() -> void:
	var gap := get_theme_constant("control_gap", Builder.TOKEN_TYPE)
	if get_theme_constant("separation") != gap:
		add_theme_constant_override("separation", gap)
	_apply_size()


func _apply_size() -> void:
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	var secondary := get_theme_color("text_secondary", Builder.TOKEN_TYPE)
	for mark_name: StringName in GLYPH_RATIO:
		var slot := get_node(NodePath(mark_name)) as Control
		var side := get_mark_size_pt(mark_name) * units
		var inset := side * (1.0 - float(GLYPH_RATIO[mark_name])) * 0.5
		slot.custom_minimum_size = Vector2.ONE * side
		var glyph := slot.get_node("Glyph") as TextureRect
		glyph.offset_left = inset
		glyph.offset_right = -inset
		glyph.offset_top = inset
		glyph.offset_bottom = -inset
		if mark_name == &"LockBadge":
			glyph.self_modulate = secondary
	_apply_counter()


func _apply_counter() -> void:
	var side_pt := get_mark_size_pt(&"CounterBadge")
	var side := side_pt * get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	var font_size := get_theme_font_size("font_size", _label.theme_type_variation)
	_label.add_theme_font_size_override("font_size", maxi(1, roundi(font_size * side_pt / COUNTER_PT)))
	_label.text = "99+" if count > 99 else str(count)
	var width := ceilf(_label.get_minimum_size().x + side * COUNTER_SIDE_PADDING_RATIO * 2.0)
	$CounterBadge.custom_minimum_size = Vector2(maxf(side, width), side)


func _apply_visibility() -> void:
	for mark_name: StringName in MARK_RATIO:
		get_node(NodePath(mark_name)).visible = mark.is_empty() or mark == mark_name
	var loading := mark == &"LoadingRing"
	if loading and not is_processing():
		_ring_started_ms = Time.get_ticks_msec()
	set_process(loading)
	if not loading:
		var glyph := get_node(NodePath("LoadingRing/Glyph")) as TextureRect
		glyph.rotation = 0.0
		glyph.self_modulate = Color.WHITE
	update_minimum_size()
