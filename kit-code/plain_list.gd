## Прокрутка списка строк plain_row: строки стоят на полях окна, полоса прокрутки — в правом поле и строк не сдвигает.
## Внутри: ScrollContainer → MarginContainer → содержимое.
## Окно данных на ПК (Св-72) раскладывает строки в две колонки: группы не разрываются, колонки по высоте.
extends MarginContainer

const Row := preload("res://ui/kit/plain_row.gd")
const Frame := preload("res://ui/kit/window_frame.gd")
const Builder := preload("res://ui/theme/soulmarked_theme.gd")
## Воздух между группами строк.
const GROUP_GAP_PT := 20.0
const GAP_META := &"plain_list_group_gap"
const GAP_HEIGHT_META := &"plain_list_gap_height"
const ORDER_META := &"plain_list_order"
## Поле между строкой и полосой прокрутки: значения не упираются в полосу (замечание критика, №15).
const BAR_GAP_PT := 8.0
## Перестановка блоков между колонками: блок — группа строк с воздухом перед ней. Данные Статистики
## складываются в колонки так, чтобы высота большей колонки была наименьшей; порядок внутри колонки сохраняется.
## Перестановка принимается, только если выигрывает больше этой доли высоты против порядка «слева направо».
const REORDER_GAIN := 0.10

## Блоки можно менять местами между колонками (Статистика); Настройки идут слева направо.
@export var reorder_blocks := false

## Высота строк изменилась (перенос по новой ширине, скрытая строка): окну пора пересчитать место.
signal content_resized

var _columns := 1
var _pair: HBoxContainer
var _second: VBoxContainer
var _first: VBoxContainer


func _ready() -> void:
	_rows()
	var bleed := roundi(Row.BLEED_PT * Row.UNIT)
	var bar := roundi(Builder.SCROLL_BAR_PT * Row.UNIT)
	var scroll := get_child(0) as ScrollContainer
	var field := scroll.get_child(0) as MarginContainer
	# Слева строка заходит в поле окна на bleed, справа полоса стоит целиком в поле окна, а строки
	# заканчиваются за BAR_GAP_PT до неё: значения не лежат под полосой.
	add_theme_constant_override("margin_left", -bleed)
	add_theme_constant_override("margin_right", -bar)
	field.add_theme_constant_override("margin_left", bleed)
	field.add_theme_constant_override("margin_right", roundi(BAR_GAP_PT * Row.UNIT))
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	scroll.add_theme_constant_override("scrollbar_h_separation", 0)


static func group_gap(height_pt := GROUP_GAP_PT) -> Control:
	var gap := Control.new()
	gap.set_meta(GAP_META, true)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gap.custom_minimum_size.y = height_pt * Row.UNIT
	gap.set_meta(GAP_HEIGHT_META, gap.custom_minimum_size.y)
	return gap


func get_columns() -> int:
	return _columns


## Одна или две колонки. Во второй — хвост списка с границы группы, при которой колонки ближе всего по высоте.
func set_columns(count: int) -> void:
	count = clampi(count, 1, 2)
	var rows := _rows()
	if rows == null:
		return
	if count == 1:
		if _second != null:
			var parts := _ordered()
			for part: Control in parts:
				if part.get_parent() != rows:
					part.reparent(rows, false)
				_show_gap(part, true)
			for index in parts.size():
				rows.move_child(parts[index], index)
			for part: Control in parts:
				if part.has_method("_sync_line"):
					part.call_deferred("_sync_line")
			_second.hide()
		_columns = 1
		return
	if _pair == null:
		var field := rows.get_parent()
		_pair = HBoxContainer.new()
		_pair.name = "Columns"
		_pair.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_pair.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_pair.add_theme_constant_override("separation", roundi(Frame.COLUMN_GAP_PT * Frame.UNIT))
		field.add_child(_pair)
		field.move_child(_pair, rows.get_index())
		rows.reparent(_pair, false)
		rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_second = VBoxContainer.new()
		_second.name = "SecondColumn"
		_second.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_second.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_second.add_theme_constant_override("separation", rows.get_theme_constant("separation"))
		_second.minimum_size_changed.connect(content_resized.emit)
		_pair.add_child(_second)
	_second.show()
	_columns = 2
	_balance(rows)


## Высота строк в pt, как они стоят сейчас (в двух колонках — выше из двух).
func content_height_pt() -> float:
	var rows := _rows()
	if rows == null:
		return 0.0
	var height := rows.get_combined_minimum_size().y
	if _columns == 2 and _second != null:
		height = maxf(height, _second.get_combined_minimum_size().y)
	return height / Frame.UNIT


## Высота всех строк в одну колонку, в pt.
func one_column_height_pt() -> float:
	var rows := _rows()
	if rows == null:
		return 0.0
	var parts: Array[Control] = _ordered()
	var height := 0.0
	var count := 0
	for part: Control in parts:
		if part.visible or part.has_meta(GAP_META):
			height += _part_height(part)
			count += 1
	height += maxf(0.0, count - 1.0) * rows.get_theme_constant("separation")
	return height / Frame.UNIT


func _rows() -> VBoxContainer:
	if _first == null:
		var scroll := get_child(0) as ScrollContainer if get_child_count() > 0 else null
		var field := scroll.get_child(0) as Control if scroll != null and scroll.get_child_count() > 0 else null
		_first = field.get_child(0) as VBoxContainer if field != null and field.get_child_count() > 0 else null
		if _first != null:
			_first.minimum_size_changed.connect(content_resized.emit)
	return _first


## Все части списка в исходном порядке: порядок запоминается, когда все части ещё в первой колонке.
func _ordered() -> Array[Control]:
	var parts: Array[Control] = []
	for column: Node in [_rows(), _second]:
		if column == null:
			continue
		for child: Node in column.get_children():
			if child is Control:
				parts.append(child)
	var next := 0
	for part: Control in parts:
		if part.has_meta(ORDER_META):
			next = maxi(next, int(part.get_meta(ORDER_META)) + 1)
	for part: Control in parts:
		if not part.has_meta(ORDER_META):
			part.set_meta(ORDER_META, next)
			next += 1
	parts.sort_custom(func(a: Control, b: Control) -> bool: return int(a.get_meta(ORDER_META)) < int(b.get_meta(ORDER_META)))
	return parts


func _part_height(part: Control) -> float:
	if part.has_meta(GAP_META):
		return float(part.get_meta(GAP_HEIGHT_META, part.get_combined_minimum_size().y))
	return part.get_combined_minimum_size().y if part.visible else 0.0


## Воздух между группами: в начале колонки он не нужен.
func _show_gap(part: Control, shown: bool) -> void:
	if part.has_meta(GAP_META):
		part.visible = shown


## Блоки: группа строк с воздухом перед ней. Блок — единица, которую колонки не рвут.
func _blocks(parts: Array[Control]) -> Array:
	var blocks: Array = []
	var current: Array[Control] = []
	for part: Control in parts:
		if part.has_meta(GAP_META) and not current.is_empty():
			blocks.append(current)
			current = []
		current.append(part)
	if not current.is_empty():
		blocks.append(current)
	return blocks


## Высота колонки из блоков: воздух в её начале не считается.
func _column_height(blocks: Array, separation: float) -> float:
	var height := 0.0
	var count := 0
	for block_index in blocks.size():
		var block: Array = blocks[block_index]
		for part_index in block.size():
			var part: Control = block[part_index]
			if block_index == 0 and part_index == 0 and part.has_meta(GAP_META):
				continue
			if part.visible or part.has_meta(GAP_META):
				height += _part_height(part)
				count += 1
	return height + maxf(0.0, count - 1.0) * separation


## Раскладка блоков по двум колонкам: наименьшая высота большей колонки. Сначала порядок «слева направо»
## (хвост списка во второй колонке); перестановка — только если она заметно ниже (`reorder_blocks`).
func _balance(rows: VBoxContainer) -> void:
	var parts := _ordered()
	var blocks := _blocks(parts)
	var separation := float(rows.get_theme_constant("separation"))
	var count := blocks.size()
	var best_mask := 0
	var best_height := INF
	var tail_height := INF
	var tail_mask := 0
	for mask in range(1 << count):
		var is_tail := _is_tail_mask(mask, count)
		if not is_tail and not reorder_blocks:
			continue
		var first: Array = []
		var second: Array = []
		for index in count:
			(second if mask & (1 << index) != 0 else first).append(blocks[index])
		var height := maxf(_column_height(first, separation), _column_height(second, separation))
		if is_tail and height < tail_height:
			tail_height = height
			tail_mask = mask
		if height < best_height:
			best_height = height
			best_mask = mask
	# Порядок «слева направо» сохраняется, если перестановка выигрывает мало.
	if tail_height < INF and tail_height - best_height <= tail_height * REORDER_GAIN:
		best_mask = tail_mask
	# Первый блок списка всегда в первой колонке.
	if best_mask & 1 != 0:
		best_mask = ((1 << count) - 1) ^ best_mask
	var columns: Array = [[], []]
	for index in count:
		columns[1 if best_mask & (1 << index) != 0 else 0].append_array(blocks[index])
	var targets: Array = [rows, _second]
	for column_index in 2:
		var target: VBoxContainer = targets[column_index]
		var members: Array = columns[column_index]
		for index in members.size():
			var part: Control = members[index]
			_show_gap(part, index != 0)
			if part.get_parent() != target:
				part.reparent(target, false)
			target.move_child(part, index)
	# Линия над строкой зависит от соседа выше: у первой строки колонки её нет.
	for part: Control in parts:
		if part.has_method("_sync_line"):
			part.call_deferred("_sync_line")


## Блоки второй колонки — хвост списка (в порядке «слева направо»).
static func _is_tail_mask(mask: int, count: int) -> bool:
	var seen := false
	for index in count:
		var second := mask & (1 << index) != 0
		if second:
			seen = true
		elif seen:
			return false
	return true
