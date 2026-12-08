extends Control

const Samples := preload("res://ui/kit/showcase_samples.gd")
const Cell := preload("res://ui/kit/skill_panel_cell.gd")
const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const CellScene := preload("res://ui/kit/skill_panel_cell.tscn")
const LANDSCAPE_FIT := 720.0 / 780.0

@onready var _sheet: VBoxContainer = $Sheet
@onready var _panels := GridContainer.new()
@onready var _gap := get_theme_constant("control_gap", Builder.TOKEN_TYPE)


func _ready() -> void:
	_sheet.add_theme_constant_override("separation", _gap)
	_caption(_sheet, "Печать навыков / Skill seal", &"TitleSmall")
	var seals := HBoxContainer.new()
	seals.alignment = BoxContainer.ALIGNMENT_CENTER
	seals.add_theme_constant_override("separation", _gap)
	_sheet.add_child(seals)
	for item: Array in Samples.SEAL_STATES:
		var sample := VBoxContainer.new()
		sample.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		seals.add_child(sample)
		var center := CenterContainer.new()
		center.custom_minimum_size.y = 68 * Builder.UNITS_PER_PT
		sample.add_child(center)
		var seal := Samples.make("skill_seal", item[0], "ru")
		center.add_child(seal)
		Samples.finish("skill_seal", item[0], seal)
		_caption(sample, item[1] + "\n" + item[2], &"LabelSmall")
	_panels.add_theme_constant_override("h_separation", _gap * 2)
	_panels.add_theme_constant_override("v_separation", _gap * 2)
	_sheet.add_child(_panels)
	for locale: String in ["ru", "en"]:
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", _gap)
		_panels.add_child(column)
		_caption(column, Samples.copy(locale, "Панель навыков", "Skill panel"), &"TitleSmall")
		var frame := Samples.make("skill_panel", "mixed", locale)
		var panel: Variant = frame.get_node("Component")
		var skills: Array[Dictionary] = [
			{"id": "ready", "icon": Cell.PALM, "ru": "Готова", "en": "Ready"},
			{"id": "burning_mark", "icon": preload("res://assets/ui/icons/skill_burning_mark.png"),
				"ru": "Жгучая метка", "en": "Burning Mark"},
			{"id": "active", "state": &"selected", "icon": Cell.PALM, "progress": 0.68,
				"ru": "Действует", "en": "Active"},
		]
		panel.set_skills(skills)
		column.add_child(frame)
	var interactions := HBoxContainer.new()
	interactions.alignment = BoxContainer.ALIGNMENT_CENTER
	interactions.add_theme_constant_override("separation", _gap)
	_sheet.add_child(interactions)
	for state: String in ["hover", "pressed", "focus", "loading"]:
		var sample := VBoxContainer.new()
		interactions.add_child(sample)
		var cell := CellScene.instantiate() as Cell
		cell.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sample.add_child(cell)
		cell.set_skill({"id": "sample", "icon": Cell.PALM, "state": state}, "ru")
		var captions: Array = Samples.STATE_COPY[state]
		_caption(sample, captions[0] + "\n" + captions[1], &"LabelSmall")
	resized.connect(_layout)
	_layout()


func _caption(parent: Container, value: String, variation: StringName) -> void:
	var label := Label.new()
	label.text = value
	label.theme_type_variation = variation
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)


func _layout() -> void:
	var landscape := size.x > size.y
	_panels.columns = 2 if landscape else 1
	var factor := (LANDSCAPE_FIT if landscape else 1.0) / Builder.UNITS_PER_PT
	_sheet.scale = Vector2.ONE * factor
	_sheet.reset_size()
	_sheet.position = ((size - _sheet.size * factor) * 0.5).round()
