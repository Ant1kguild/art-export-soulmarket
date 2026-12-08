extends Control

const Samples := preload("res://ui/kit/showcase_samples.gd")
const TOKENS := &"KitTokens"
const CATALOGUE_WIDTH_PT := 1180
const PORTRAIT_WIDTH_PT := 390
const LANDSCAPE_FIT := 720.0 / 780.0

var _language := "ru"
var _clear_color: Color

@onready var scroll: ScrollContainer = $Scroll
@onready var sections: VBoxContainer = $Scroll/Margin/Content/Sections
@onready var _margin: MarginContainer = $Scroll/Margin
@onready var _content: VBoxContainer = $Scroll/Margin/Content
@onready var _title: Label = $Scroll/Margin/Content/Header/Title
@onready var _language_button: Button = $Scroll/Margin/Content/Header/Language


func _ready() -> void:
	if get_viewport() == get_tree().root:
		_clear_color = RenderingServer.get_default_clear_color()
		RenderingServer.set_default_clear_color(get_theme_color("surface_0", TOKENS))
	var padding_y := _token("padding_y")
	_margin.add_theme_constant_override("margin_top", padding_y)
	_margin.add_theme_constant_override("margin_bottom", padding_y)
	_content.add_theme_constant_override("separation", 2 * padding_y)
	sections.add_theme_constant_override("separation", 2 * padding_y)
	_language_button.custom_minimum_size = Vector2.ONE * _token("touch_target")
	_language_button.pressed.connect(_switch_language)
	resized.connect(_layout)
	_layout()
	_build_catalogue()
	_select_capture_view()


func _exit_tree() -> void:
	if get_viewport() == get_tree().root:
		RenderingServer.set_default_clear_color(_clear_color)


func _token(key: StringName) -> int:
	return get_theme_constant(key, TOKENS)


func display_scale() -> float:
	if size.x > size.y:
		return LANDSCAPE_FIT
	return minf(1.0, size.x / (PORTRAIT_WIDTH_PT * _token("units_per_pt")))


func _layout() -> void:
	var multiplier := display_scale()
	if multiplier <= 0.0:
		return
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if size.x > size.y else ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.scale = Vector2.ONE * multiplier
	scroll.size = (size / multiplier).floor()
	var units := _token("units_per_pt")
	var pad := maxi(_token("small_gap"), floori((scroll.size.x - CATALOGUE_WIDTH_PT * units) / 2))
	_margin.add_theme_constant_override("margin_left", pad)
	_margin.add_theme_constant_override("margin_right", pad)


func _select_capture_view() -> void:
	# Метаданные унаследованной сцены также работают в очереди GPU.
	var locale := _capture_option("SHOWCASE_LANGUAGE", &"capture_language")
	if locale in ["ru", "en"]:
		set_language(locale)
	var section := _capture_option("SHOWCASE_SECTION", &"capture_section")
	if not section.is_valid_int():
		return
	var target := sections.get_node_or_null("Work%d" % int(section)) as Control
	if target == null:
		return
	var sample_path := _capture_option("SHOWCASE_SAMPLE", &"capture_sample")
	if not sample_path.is_empty():
		target = target.get_node_or_null(NodePath(sample_path)) as Control
	if target == null:
		return
	_margin.add_theme_constant_override("margin_bottom", ceili(size.y / display_scale()))
	await get_tree().process_frame
	var view_offset := _capture_option("SHOWCASE_OFFSET", &"capture_offset").to_int()
	var y := (target.get_global_rect().position.y - _margin.get_global_rect().position.y) / display_scale()
	set_scroll_vertical(roundi(y) - _token("small_gap") + view_offset * _token("units_per_pt"))
	print("showcase: раздел ", section, " | язык ", _language, " | смещение ", scroll.scroll_vertical,
		" ед. | слой ", "720/780" if size.x > size.y else "портрет", " (", display_scale(), ")")


func _capture_option(environment_key: String, scene_key: StringName) -> String:
	var override := OS.get_environment(environment_key)
	return override if not override.is_empty() else str(get_meta(scene_key, ""))


func set_language(locale: String) -> void:
	if locale == _language:
		return
	_language = locale
	if is_node_ready():
		for section in sections.get_children():
			section.free()
		_build_catalogue()


func _switch_language() -> void:
	set_language("en" if _language == "ru" else "ru")


func set_scroll_vertical(value: int) -> void:
	scroll.scroll_vertical = value


func get_scroll_vertical() -> int:
	return scroll.scroll_vertical


func scroll_max() -> int:
	var bar := scroll.get_v_scroll_bar()
	return maxi(0, roundi(bar.max_value - bar.page))


func _build_catalogue() -> void:
	_title.text = Samples.copy(_language, "Образцы", "UI samples")
	_title.language = _language
	_language_button.text = Samples.copy(_language, "EN", "RU")
	_language_button.accessibility_name = Samples.copy(_language, "Show in English", "Показать на русском")
	var language_index := 1 if _language == "ru" else 2
	for entry: Array in Samples.SECTIONS:
		var section := _stack(sections, "Work%d" % entry[0], _token("padding_y"))
		_label(section, entry[language_index], &"TitleSmall")
		for group: Array in entry[3]:
			var container := _stack(section, group[0], _token("small_gap"))
			if not group[language_index].is_empty():
				_label(container, group[language_index], &"LabelSmall")
			_build_group(container, group)


func _build_group(container: VBoxContainer, group: Array) -> void:
	var flow := HFlowContainer.new()
	flow.name = "Cases"
	flow.add_theme_constant_override("h_separation", _token("control_gap"))
	flow.add_theme_constant_override("v_separation", _token("padding_y"))
	container.add_child(flow)
	for item: Variant in group[4]:
		var id: String = item[0] if item is Array else item
		var cell := _stack(flow, id, _token("small_gap"))
		cell.custom_minimum_size.x = group[3] * _token("units_per_pt")
		var caption := Samples.caption(group[0], item, _language)
		if not caption.is_empty():
			var label := _label(cell, caption, &"Caption")
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var sample := Samples.make(group[0], id, _language)
		if group[0] in ["tab_bar", "list_row", "mode_bar"]:
			sample.custom_minimum_size.x = group[3] * _token("units_per_pt")
		else:
			sample.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cell.add_child(sample)
		Samples.finish(group[0], id, sample)


func _stack(parent: Container, node_name: String, gap: int) -> VBoxContainer:
	var stack := VBoxContainer.new()
	stack.name = node_name
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation", gap)
	parent.add_child(stack)
	return stack


func _label(parent: Container, caption: String, variation: StringName) -> Label:
	var label := Label.new()
	label.text = caption
	label.language = _language
	label.theme_type_variation = variation
	parent.add_child(label)
	return label
