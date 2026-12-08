extends PanelContainer

const Locale = preload("res://core/locale.gd")

enum State { EMPTY, LOADING, ERROR }

const ROW_STATE_EMPTY := 10
const ROW_STATE_LOADING := 9
const TEXT_KEYS := {
	State.EMPTY: "kit.list_view.empty",
	State.LOADING: "kit.list_view.loading",
	State.ERROR: "kit.list_view.error",
}

@export var state: State = State.EMPTY:
	set = set_state

@export var language: String = "ru":
	set = set_language

var _language_explicit := false


func _enter_tree() -> void:
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if language != active:
			set_language(active)
			_language_explicit = false


func _exit_tree() -> void:
	Locale.unbind_language(self, _on_language_changed)


func _on_language_changed(code: String) -> void:
	set_language(code)
	_language_explicit = false


func _active_language() -> String:
	return language if _language_explicit else Locale.get_language()


func set_state(value: State) -> void:
	if not TEXT_KEYS.has(value):
		return
	state = value
	if is_node_ready():
		_update()


func set_language(code: String) -> void:
	var normalized := Locale.normalize_language(code)
	if normalized.is_empty():
		return
	language = normalized
	_language_explicit = true
	if is_node_ready():
		_update()


func get_state_text() -> String:
	return Locale.tr_for(_active_language(), TEXT_KEYS[state])


func _ready() -> void:
	if not _language_explicit:
		set_language(Locale.get_language())
		_language_explicit = false
	_update()


func _update() -> void:
	var active_lang := _active_language()
	%StateLabel.language = active_lang
	%StateLabel.text = get_state_text()
	%Row.visible = state != State.ERROR
	if %Row.visible:
		%Row.set_language(active_lang)
		%Row.set("state", ROW_STATE_EMPTY if state == State.EMPTY else ROW_STATE_LOADING)
