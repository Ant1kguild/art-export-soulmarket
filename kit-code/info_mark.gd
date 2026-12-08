## Значок «i» (Р-4): касание открывает короткую подсказку-плашку в кадре, ~4 с. Один раз на термин окна.
## Подсказка идёт через `tip` кита: то же место и оформление, что у справки по удержанию.
extends TextureButton

const Tip := preload("res://ui/kit/tip.gd")
const Frame := preload("res://ui/kit/window_frame.gd")
const ICON := preload("res://assets/ui/icons/message_info_2x.png")
const SIZE_PT := 28.0
const SHOW_SECONDS := 4.0

var text := "":
	set(value):
		text = value
		Tip.bind(self, value)

var _timer := Timer.new()


func _init() -> void:
	texture_normal = ICON
	ignore_texture_size = true
	stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	custom_minimum_size = Vector2.ONE * SIZE_PT * Frame.UNIT
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	focus_mode = Control.FOCUS_ALL
	modulate = Color(1, 1, 1, 0.85)
	_timer.one_shot = true
	add_child(_timer)
	_timer.timeout.connect(func() -> void: Tip._on_leave(self))
	pressed.connect(_open)


func _open() -> void:
	if text.is_empty():
		return
	Tip._arm(self, false, 0.01)
	_timer.start(SHOW_SECONDS)
