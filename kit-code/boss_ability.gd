extends TextureRect

const Tip := preload("res://ui/kit/tip.gd")
const Locale = preload("res://core/locale.gd")
const Marks = preload("res://ui/kit/state_marks.gd")
const STATES := [&"normal", &"empty"]

var _state := &"normal"
var _remaining := ""
var _language := "ru"
var _language_explicit := false

@onready var _icon: TextureRect = $Icon
@onready var _badge: Marks = $Remaining


func _enter_tree() -> void:
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _language != active:
			_language = active
			if is_node_ready():
				_refresh()


func _exit_tree() -> void:
	Locale.unbind_language(self, _on_language_changed)


func _on_language_changed(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_refresh()


func _active_language() -> String:
	return _language if _language_explicit else Locale.get_language()


func _ready() -> void:
	_badge.minimum_size_changed.connect(_place_badge)
	resized.connect(_place_badge)
	_refresh()


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func get_state() -> StringName:
	return _state


func set_state(value: StringName) -> bool:
	if value not in STATES:
		return false
	_state = value
	_refresh()
	return true


func set_icon(value: Texture2D) -> void:
	$Icon.texture = value
	_refresh()


func set_remaining(text: String) -> void:
	_remaining = text.strip_edges()
	_refresh()


func set_language(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = true
	_refresh()


func _refresh() -> void:
	if not is_node_ready():
		return
	_language = _active_language()
	visible = _state == &"normal" and _icon.texture != null
	_badge.visible = _remaining.is_valid_int() and _remaining.to_int() >= 0
	_badge.count = _remaining.to_int()
	Tip.bind(self, Locale.tr_for(_language, "kit.boss_ability.remaining", {"remaining": _remaining}) if _badge.visible else "")
	_place_badge()


func _place_badge() -> void:
	if not _badge.visible:
		return
	_badge.reset_size()
	_badge.position = size - _badge.get_combined_minimum_size()
