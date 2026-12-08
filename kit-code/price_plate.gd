## Плашка цены (Р-2, GDD 12 `w.price`): ресурсы значками кита в слоте, без «есть / нужно» и слэша.
## Хватает — светлое число; не хватает — красное с подписью «у вас N». Ширина слота ресурса от числа не зависит.
## Использование: `plate.set_prices([{"resource": "souls", "amount": "8", "have": "5", "short": true}])`.
## Для предметов без валютного значка передайте `icon` (Texture2D).
extends VBoxContainer

const Money := preload("res://ui/kit/money.gd")
const Locale := preload("res://core/locale.gd")
const Frame := preload("res://ui/kit/window_frame.gd")
const SLOT_PT := 96.0
const MONEY_PT := 22.0

var _row := HBoxContainer.new()
var _entries: Array = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override("separation", roundi(12.0 * Frame.UNIT))
	add_child(_row)


func set_prices(entries: Array) -> void:
	_entries = entries
	for child in _row.get_children():
		_row.remove_child(child)
		child.queue_free()
	for entry: Dictionary in entries:
		_row.add_child(_slot(entry))


func entries() -> Array:
	return _entries


func _slot(entry: Dictionary) -> Control:
	var short: bool = entry.get("short", false)
	var slot := VBoxContainer.new()
	slot.custom_minimum_size.x = SLOT_PT * Frame.UNIT
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_theme_constant_override("separation", 0)
	var money := Money.new()
	money.size_pt = MONEY_PT
	money.alignment = BoxContainer.ALIGNMENT_CENTER
	money.set_money(str(entry.amount), str(entry.resource))
	if short:
		money.ink = Money.SHORT_INK
	slot.add_child(money)
	var extra := entry.get("icon") as Texture2D
	if extra != null:
		var icon := TextureRect.new()
		icon.texture = extra
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2.ONE * 28.0 * Frame.UNIT
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		money.add_child(icon)
		money.move_child(icon, 0)
	if short and entry.has("have"):
		var caption := Label.new()
		caption.theme_type_variation = &"Caption"
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.text = Locale.tr_key("w.price.have", {"amount": entry.have})
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(caption)
	return slot
