extends Control

signal selection_changed(index: int)
## Касание закрытого места: экран показывает подпись условия, например сообщением.
signal locked_tab_pressed(index: int, caption: String)

const Tab = preload("res://ui/kit/tab.gd")
const Locale = preload("res://core/locale.gd")
const DeviceSettings = preload("res://core/device_settings.gd")
## Пять постоянных мест портретной панели (GDD 12 §3.5, В-1 от 30.11.2026):
## места не меняются, закрытое стоит серым с замком; пороги читаются из ui_unlocks.json.
const SECTION_IDS := ["tab.squad", "tab.relics", "tab.inventory", "tab.guild", "tab.more"]

@export_enum("ru", "en") var language: String = "ru"
@export var label_keys: PackedStringArray

var _language_explicit := false

@onready var _row: HBoxContainer = $Row


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if is_node_ready():
		if not _language_explicit:
			var active := Locale.get_language()
			if language != active:
				set_language(active)
				_language_explicit = false
	elif not _language_explicit and language == "ru":
		language = Locale.get_language()


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_layout.call_deferred()


func _on_language_changed(code: String) -> void:
	set_language(code)
	_language_explicit = false


func _ready() -> void:
	for index in _row.get_child_count():
		var tab := _row.get_child(index) as Tab
		tab.pressed.connect(select_tab.bind(index))
		tab.gui_input.connect(_locked_input.bind(index))
	_row.minimum_size_changed.connect(_layout)
	resized.connect(_layout)
	var initial_explicit := _language_explicit or language != "ru"
	if not initial_explicit:
		language = Locale.get_language()
	set_language(language)
	_language_explicit = initial_explicit
	_layout()


func _get_minimum_size() -> Vector2:
	return Vector2(_width_with_inset(0), _row.get_combined_minimum_size().y) if _row else Vector2.ZERO


func _width_with_inset(inset: int) -> float:
	var width := 0.0
	for tab: Tab in _row.get_children():
		width += tab.get_width_with_inset(inset)
	return width


## Поля подписи 8 pt: шов рамки в 3–4 pt от края, подпись не ближе 4 pt к шву; кегль 12 pt и сжатый межбуквенный шаг (tab.GLYPH_SPACING) (кадр Chrome 360×640, разбор 30.11.2026).
const MIN_LABEL_INSET_PT := 8


func _layout() -> void:
	# Места равной ширины; длинная подпись уменьшается шрифтом, поля не отдаются.
	var inset := maxi(get_theme_constant("label_inset", Tab.THEME_TYPE), MIN_LABEL_INSET_PT * Tab.Builder.UNITS_PER_PT)
	var count := _row.get_child_count()
	var gap := float(_row.get_theme_constant("separation"))
	var slot := (size.x - gap * maxi(0, count - 1)) / maxi(1, count) if size.x > 0.0 else 0.0
	# Один кегль на все подписи — наименьший из нужных (разбор 30.11.2026: «Инвентарь» был мельче соседей).
	var font_size := 0
	if slot > 0.0:
		for tab: Tab in _row.get_children():
			var fitted := tab.fitted_font_size(slot, inset)
			font_size = fitted if font_size == 0 else mini(font_size, fitted)
	for tab: Tab in _row.get_children():
		tab.set_label_inset(inset)
		tab.set_label_font_size(font_size)
		tab.fit_label(slot)
	update_minimum_size()


func get_tab(index: int) -> Tab:
	return _row.get_child(index) as Tab


func select_tab(index: int) -> void:
	if index < 0 or index >= _row.get_child_count():
		return
	var tab := get_tab(index)
	if tab.disabled or tab.get_state() == &"selected":
		return
	for entry: Tab in _row.get_children():
		if entry.get_state() == &"selected":
			entry.set_state(&"normal")
	tab.set_state(&"selected")
	selection_changed.emit(index)


func set_language(code: String) -> void:
	language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = true
	if not is_node_ready():
		return
	for index in mini(label_keys.size(), _row.get_child_count()):
		get_tab(index).set_label(label_keys[index], language)
	_layout()


## Задаёт рассчитанное закрытое состояние и подпись места index без вычисления порогов.
func set_tab_locked(index: int, locked: bool, caption: String = "") -> void:
	if index < 0 or index >= _row.get_child_count():
		return
	get_tab(index).set_locked_state(locked, caption)


func get_unlock_caption(index: int) -> String:
	if index < 0 or index >= _row.get_child_count():
		return ""
	return get_tab(index).get_unlock_caption()


func _locked_input(event: InputEvent, index: int) -> void:
	var tab := get_tab(index)
	if not tab.is_locked():
		return
	var released: bool = (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed) \
		or (event is InputEventScreenTouch and not event.pressed)
	if released:
		locked_tab_pressed.emit(index, tab.get_unlock_caption())
