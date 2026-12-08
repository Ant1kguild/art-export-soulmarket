## Лист фильтров кита (Св-77): группы чипов, выбор применяется сразу, кнопки «Применить» нет.
## Внизу — «Сбросить» и «Готово» (закрыть лист). Строки полей и чипы собираются из описания групп.
extends VBoxContainer

signal selection_changed(dimension: String, value: String)
signal reset_requested
signal close_requested

const Chip := preload("res://ui/kit/chip.gd")
const ChipScene := preload("res://ui/kit/chip.tscn")
const ButtonSecondary := preload("res://ui/kit/button_secondary.tscn")
const ButtonPrimary := preload("res://ui/kit/button_primary.tscn")
const ACTION_SLOT_PT := 142

var _title := Label.new()
var _summary := Label.new()
var _scroll := ScrollContainer.new()
var _groups_box := VBoxContainer.new()
var _reset: Button
var _done: Button
## dimension -> Array[Chip]
var _chips: Dictionary = {}


func _ready() -> void:
	theme_type_variation = &"WindowLayout"
	_title.theme_type_variation = &"WindowMessage"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_title)
	_summary.theme_type_variation = &"ListRowMeta"
	_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_summary)
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_groups_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_groups_box.theme_type_variation = &"WindowLayout"
	_scroll.add_child(_groups_box)
	var actions := HBoxContainer.new()
	actions.theme_type_variation = &"WindowActions"
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(actions)
	_reset = ButtonSecondary.instantiate()
	_done = ButtonPrimary.instantiate()
	for button: Button in [_reset, _done]:
		button.compact_label = true
		button.content_inset_pt = 12.0
		button.set_frame_width_pt(ACTION_SLOT_PT)
		actions.add_child(button)
	_done.frame_height_pt = 44
	_done.price = ""
	_reset.pressed.connect(reset_requested.emit)
	_done.pressed.connect(close_requested.emit)


## groups: [{id, title, options: [{value, label}]}]; selected: dimension -> value.
func rebuild(title: String, groups: Array, selected: Dictionary, reset_label: String, done_label: String) -> void:
	_title.text = title
	_reset.action_label = reset_label
	_done.action_label = done_label
	for child in _groups_box.get_children():
		_groups_box.remove_child(child)
		child.queue_free()
	_chips.clear()
	for group: Dictionary in groups:
		var caption := Label.new()
		caption.theme_type_variation = &"LabelSmall"
		caption.text = str(group.title)
		_groups_box.add_child(caption)
		var flow := HFlowContainer.new()
		flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		flow.theme_type_variation = &"OptionFields"
		_groups_box.add_child(flow)
		var chips: Array[Chip] = []
		for option: Dictionary in group.options:
			var chip := ChipScene.instantiate() as Chip
			chip.action_label = str(option.label)
			chip.value = str(option.value)
			chip.selected = selected.get(group.id, "") == chip.value
			chip.selection_changed.connect(_on_chip.bind(str(group.id), chip))
			flow.add_child(chip)
			chips.append(chip)
		_chips[str(group.id)] = chips


func set_title(text: String) -> void:
	_title.text = text


## Пустая строка прячет итог: когда счётчик «Показано N из M» уже стоит над листом, второй не нужен.
func set_summary(text: String) -> void:
	_summary.text = text
	_summary.visible = not text.is_empty()


func focus_first() -> void:
	for chips: Array in _chips.values():
		if not chips.is_empty():
			chips[0].grab_focus(true)
			return


func _on_chip(on: bool, dimension: String, chip: Chip) -> void:
	# В группе выбран один чип; повторное касание снимает фильтр.
	var next_value := chip.value if on else ""
	for other: Chip in _chips[dimension]:
		if other != chip:
			other.selected = false
	selection_changed.emit(dimension, next_value)


## Синхронизирует выбор с внешним состоянием без сигналов.
func sync_selection(selected: Dictionary) -> void:
	for dimension: String in _chips:
		for chip: Chip in _chips[dimension]:
			chip.selected = selected.get(dimension, "") == chip.value
