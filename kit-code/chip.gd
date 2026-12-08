## Чип кита: метка-переключатель фильтра или снимаемая метка активного фильтра (Св-77).
## Основа — кнопка кита: слот и рамка те же, ширину задаёт слот, а не текст. Выбран — охра, не выбран — сланец.
## Снимаемый чип показывает «×» после подписи и по касанию сообщает remove_requested.
extends "res://ui/kit/kit_button.gd"

signal selection_changed(selected: bool)
signal remove_requested

const CLOSE_GLYPH := preload("res://assets/ui/icons/hud_close_2x.png")

## Значение, которое чип несёт в фильтр («rare»); пустое — «все».
var value := ""
var selected := false:
	set(new_value):
		if selected == new_value:
			return
		selected = new_value
		_sync_variation()
## Снимаемый чип: «×» после подписи, касание снимает фильтр.
var removable := false:
	set(new_value):
		removable = new_value
		trailing_icon = CLOSE_GLYPH if removable else null


func _ready() -> void:
	super()
	pressed.connect(_on_pressed)
	_sync_variation()


func _on_pressed() -> void:
	if removable:
		remove_requested.emit()
		return
	selected = not selected
	selection_changed.emit(selected)


func _sync_variation() -> void:
	var wanted := &"PrimaryButton" if selected else &"SecondaryButton"
	if theme_type_variation != wanted:
		theme_type_variation = wanted
		set_meta("selected", selected)
		_refresh()
	elif is_node_ready():
		_refresh()
