extends Control

const BattlePath = preload("res://ui/baseline/battle_path.gd")
const ThemeBuilder = preload("res://ui/theme/soulmarked_theme.gd")

@onready var _samples: VBoxContainer = $Samples
@onready var _russian: Label = $Samples/Russian/Message
@onready var _english: Label = $Samples/English/Message


func _ready() -> void:
	_russian.text = BattlePath.CHAT_MESSAGES.ru
	_english.text = BattlePath.CHAT_MESSAGES.en
	if "--measure-chat" in OS.get_cmdline_user_args():
		_measure()
		get_tree().quit()
		return

	_samples.add_theme_constant_override("separation", get_theme_constant("v_separation", &"ToastSheet"))
	resized.connect(_layout)
	_layout()


func _measure() -> void:
	var font := ThemeBuilder.tabular_font(ThemeBuilder.BOLD)
	for font_size in [24, 25, 26]:
		for label in [_russian, _english]:
			var line := TextLine.new()
			line.add_string(label.text, font, font_size, label.language)
			print("%d ед. · %s · %.2f ед." % [font_size, label.language.to_upper(), line.get_line_width()])


func _layout() -> void:
	var sample_size := _samples.get_combined_minimum_size()
	var inset := get_theme_constant("padding_x", ThemeBuilder.TOKEN_TYPE)
	var scale_factor := clampf((size.x - 2.0 * inset) / sample_size.x, 0.01, 1.0)
	_samples.size = sample_size
	_samples.scale = Vector2.ONE * scale_factor
	_samples.position = ((size - sample_size * scale_factor) * 0.5).floor()
