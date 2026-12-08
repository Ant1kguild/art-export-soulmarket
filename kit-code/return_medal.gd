## Медальон итога пути (Св-104, №13/32): «+105 душ» и «Урон ×128 → ×141» на сцене, окна итога нет.
## Показывается 2,5 с и не ловит нажатия вне себя; первый итог держится, пока игрок не коснётся медальона.
## Душа, заглушки нет: чаша и душа — рисунки кита (soul_bowl).
extends Control

signal dismissed

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const Locale := preload("res://core/locale.gd")
const BOWL := preload("res://assets/ui/icons/soul_bowl_full_2x.png")
const WIDTH_PT := 240.0
const HEIGHT_PT := 92.0
const SHOW_S := 2.5
const BOWL_PT := 44.0
const UNIT := float(Builder.UNITS_PER_PT)

var _gain: Label
var _power: Label
var _hint: Label
var _timer: SceneTreeTimer
var _tween: Tween
var held := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	size = Vector2(WIDTH_PT, HEIGHT_PT) * UNIT
	var plate := Panel.new()
	plate.name = "Plate"
	plate.theme_type_variation = &"BattleModeCaption"
	plate.set_anchors_preset(Control.PRESET_FULL_RECT)
	plate.mouse_filter = Control.MOUSE_FILTER_STOP
	plate.gui_input.connect(_on_plate_input)
	add_child(plate)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12.0 * UNIT
	row.offset_right = -12.0 * UNIT
	row.add_theme_constant_override("separation", roundi(12.0 * UNIT))
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(row)
	var bowl := TextureRect.new()
	bowl.texture = BOWL
	bowl.custom_minimum_size = Vector2.ONE * BOWL_PT * UNIT
	bowl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bowl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bowl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bowl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bowl)
	var copy := VBoxContainer.new()
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", 0)
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(copy)
	_gain = _label(&"WindowMessageLarge", copy)
	_power = _label(&"MetaPrimary", copy)
	_hint = _label(&"MetaSecondary", copy)


static func _label(variation: StringName, parent: Control) -> Label:
	var label := Label.new()
	label.theme_type_variation = variation
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(label)
	return label


func get_texts() -> PackedStringArray:
	return PackedStringArray([_gain.text, _power.text])


## Показывает итог: души и рост урона «было → стало». sticky — первый итог, до касания.
func show_result(gain: String, power_from: String, power_to: String, sticky: bool) -> void:
	_gain.text = Locale.tr_key("return.medal.gain", {"gain": gain})
	_power.text = Locale.tr_key("return.medal.power", {"from": power_from, "to": power_to}) \
			if not power_from.is_empty() else ""
	_power.visible = not power_from.is_empty()
	held = sticky
	_hint.text = Locale.tr_key("return.medal.first") if sticky else ""
	_hint.visible = sticky
	if _timer != null and _timer.timeout.is_connected(_on_timeout):
		_timer.timeout.disconnect(_on_timeout)
	show()
	if _tween != null:
		_tween.kill()
	modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, 0.2)
	if not sticky:
		_timer = get_tree().create_timer(SHOW_S)
		_timer.timeout.connect(_on_timeout)


func dismiss() -> void:
	if not visible:
		return
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 0.0, 0.3)
	_tween.tween_callback(func() -> void:
		hide()
		held = false
		dismissed.emit())


func _on_timeout() -> void:
	if not held:
		dismiss()


func _on_plate_input(event: InputEvent) -> void:
	var released: bool = (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed) \
		or (event is InputEventScreenTouch and not event.pressed)
	if released:
		accept_event()
		dismiss()
