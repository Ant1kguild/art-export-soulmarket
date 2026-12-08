extends OptionButton


func _ready() -> void:
	custom_minimum_size.y = get_theme_constant("touch_target", "KitTokens")
	var popup := get_popup()
	popup.theme_type_variation = &"OptionFieldMenu"
	popup.about_to_popup.connect(_limit_menu_height)
	resized.connect(fit_label)
	theme_changed.connect(fit_label.call_deferred)
	item_selected.connect(fit_label.unbind(1))


func fit_label() -> void:
	if size.x <= 0.0:
		return
	var base_size := get_theme_font_size("font_size", "LabelSmall")
	var font := get_theme_font("font")
	var frame := get_theme_stylebox("normal")
	var arrow := get_theme_icon("arrow")
	var available := size.x - frame.get_minimum_size().x - get_theme_constant("arrow_margin") - arrow.get_width()
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, base_size).x
	var fitted_size := maxi(1, floori(base_size * minf(1.0, available / maxf(1.0, width))))
	if get_theme_font_size("font_size") != fitted_size:
		add_theme_font_size_override("font_size", fitted_size)


func _limit_menu_height() -> void:
	# PopupMenu измеряется в пикселях окна, а не в единицах холста.
	var window_size := get_window().size
	get_popup().max_size = Vector2i(window_size.x, floori(window_size.y * 0.5))
