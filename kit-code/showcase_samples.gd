## Варианты из работ 10–27. Образцы используют публичные методы компонентов.
extends RefCounted

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const Row := preload("res://ui/kit/list_row.gd")
const Card := preload("res://ui/kit/card.gd")
const ElementSample := preload("res://ui/kit/element_badge_sample.gd")
const RarityLadder := preload("res://ui/kit/rarity_frame_ladder.gd")
const SkillPanel := preload("res://ui/kit/skill_panel.gd")
const SkillCell := preload("res://ui/kit/skill_panel_cell.gd")
const Portrait := preload("res://ui/kit/rarity_frame_ladder_portrait.webp")
const ScrollIcon := preload("res://assets/ui/icons/hud_scroll_2x.png")
const WINDOW_CONFIRM := "Panel/Layout/Actions/Confirm"
const RETURN_CAPTION := "return_window/Content/return_button/Content/Center/Stack/First/Label"
const SCENES := {
	"state_marks": preload("res://ui/kit/state_marks.tscn"),
	"button_primary": preload("res://ui/kit/button_primary.tscn"),
	"button_price": preload("res://ui/kit/button_primary.tscn"),
	"button_secondary": preload("res://ui/kit/button_secondary.tscn"),
	"button_danger": preload("res://ui/kit/button_danger.tscn"),
	"icon_button": preload("res://ui/kit/icon_button.tscn"),
	"skill_seal": preload("res://ui/kit/skill_seal.tscn"),
	"skill_panel": preload("res://ui/kit/skill_panel.tscn"),
	"skill_panel_cell": preload("res://ui/kit/skill_panel_cell.tscn"),
	"step_button": preload("res://ui/kit/step_button.tscn"),
	"tab_bar": preload("res://ui/kit/tab_bar.tscn"),
	"tab": preload("res://ui/kit/tab.tscn"),
	"stage_plate": preload("res://ui/kit/stage_plate.tscn"),
	"currency_chip": preload("res://ui/kit/currency_chip.tscn"),
	"health_bar": preload("res://ui/kit/health_bar.tscn"),
	"boss_health": preload("res://ui/kit/boss_health.tscn"),
	"boss_ability": preload("res://ui/kit/boss_ability.tscn"),
	"progress_line": preload("res://ui/kit/progress_line.tscn"),
	"power_plate": preload("res://ui/kit/power_plate.tscn"),
	"toast": preload("res://ui/kit/toast.tscn"),
	"number_label": preload("res://ui/kit/number_label.tscn"),
	"chat_line": preload("res://ui/kit/chat_line.tscn"),
	"element_badge": preload("res://ui/kit/element_badge.tscn"),
	"rarity_frame": preload("res://ui/kit/rarity_frame.tscn"),
	"card": preload("res://ui/kit/card.tscn"),
	"list_row": preload("res://ui/kit/list_row.tscn"),
	"window": preload("res://ui/kit/window.tscn"),
	"close_button": preload("res://ui/kit/close_button.tscn"),
	"title_banner": preload("res://ui/kit/title_banner.tscn"),
	"relic_plate": preload("res://ui/kit/relic_plate.tscn"),
	"return_window": preload("res://ui/baseline/return.tscn"),
	"mode_bar": preload("res://ui/kit/mode_bar.tscn"),
	"stake_plate": preload("res://ui/kit/stake_plate.tscn"),
}
const STATE_COPY := {
	"normal": ["Обычное", "Normal"], "hover": ["Наведение", "Hover"],
	"pressed": ["Нажатие", "Pressed"], "disabled": ["Недоступно", "Disabled"],
	"focus": ["Фокус", "Focus"], "selected": ["Выбрано", "Selected"],
	"locked": ["Закрыто", "Locked"], "new": ["Новое", "New"],
	"notification": ["Счётчик", "Counter"], "loading": ["Загрузка", "Loading"],
	"empty": ["Пусто", "Empty"], "error": ["Ошибка", "Error"],
}
const BUTTON_STATES := ["normal", "hover", "pressed", "disabled", "focus"]
const STEPS := ["normal_one", "normal_ten", "normal_twenty_five", "normal_hundred", "normal_to_skill", "normal_max"]
const PROGRESS_VALUES := {"normal_quarter": 0.25, "normal_seventy": 0.7, "normal_full": 1.0}
const CURRENCIES := ["gold", "souls", "crystals", "abyss_shards", "trade_coins"]
const RANKS := ["common", "uncommon", "rare", "epic", "heroic", "legendary", "mythic", "celestial",
	"primordial", "ascended", "galactic"]
const TOAST_COPY := {
	"normal_reward": ["Получено: 25 осколков Бездны", "Received: 25 Abyss shards"],
	"normal_success": ["Герой нанят", "Hero recruited"],
	"normal_warning": ["Впереди опасность", "Danger ahead"],
	"normal_error": ["Нет связи с сервером", "Server unreachable"],
	"normal_information": ["Открыт новый этап", "New stage unlocked"],
}
const NUMBER_VALUES := {
	"normal_hit": [&"hit", "1.25K"], "normal_critical": [&"crit", "5.10K"],
	"normal_gold": [&"gold", "+340"], "normal_souls": [&"souls", "+28"],
}
const SKILLS := [
	["mark_barrage", "Шквал меток", "Mark Barrage"], ["weak_spot", "Слабое место", "Weak Spot"],
	["essence_surge", "Прилив эссенции", "Essence Surge"], ["golden_hour", "Золотой час", "Golden Hour"],
	["coinstrike", "Монетный удар", "Coinstrike"], ["delve", "Погружение", "Descent"],
	["burning_mark", "Жгучая метка", "Burning Mark"], ["echo", "Эхо", "Echo"],
	["second_wind", "Второе дыхание", "Second Wind"],
]
const SEAL_STATES := [
	["calm", "Навыки готовы", "Skills ready"], ["boss_pulse", "Пульс на боссе", "Boss pulse"],
	["none_ready", "Нет готовых", "None ready"],
]
const SECTIONS := [
	[10, "Знаки состояний", "State marks", [["state_marks", "", "", 82, ["locked", "new", "notification", "loading"]]]],
	[11, "Кнопки", "Buttons", [
		["button_primary", "Основная", "Primary", 112, BUTTON_STATES + ["locked", "loading"]],
		["button_secondary", "Вторичная", "Secondary", 112, BUTTON_STATES + [["normal_back", "Назад «←»", "Back «←»"]]],
		["button_danger", "Опасная", "Danger", 112, BUTTON_STATES],
		["button_price", "Цена", "Price", 112, ["normal", "disabled"]],
	]],
	[12, "Кнопка-значок", "Icon button", [["icon_button", "", "", 92, [
		["normal_44", "44 pt", "44 pt"], ["normal_48", "48 pt", "48 pt"],
		["normal", "56 pt", "56 pt"], "hover", "pressed", "disabled", "focus", "new", "notification", "locked",
	]]]],
	[13, "Печать навыков", "Skill seal", [["skill_seal", "", "", 68, SEAL_STATES]]],
	[14, "Панель навыков", "Skill drawer", [
		["skill_panel", "", "", 366,
			[["mixed", "Готовые, действующие и перезарядка", "Ready, active and on cooldown"],
				["empty", "Нет готовых", "None ready"]]],
		["skill_panel_cell", "Действия", "Actions", 70, ["hover", "pressed", "focus", "loading"]],
	]],
	[15, "Кнопка шага", "Step selector", [["step_button", "", "", 106, STEPS + ["hover", "pressed", "focus"]]]],
	[16, "Вкладки", "Tabs", [
		["tab_bar", "", "", 370, [["normal", "Навигация", "Navigation"],
			["normal_locked", "Закрытые места · «Откроется на этапе N»", "Locked slots · «Opens at stage N»"]]],
		["tab", "", "", 74, ["normal", "hover", "pressed", "focus", "selected", "notification", "locked"]],
	]],
	[17, "Плашка этапа", "Stage plate", [["stage_plate", "", "", 182, [
		["normal_forward", "Вперёд", "Advance"], ["selected_stand", "Стоять", "Stay"],
		["normal_path", "Пять насечек", "Five notches"], ["normal_boss", "Босс", "Boss"],
		["normal_limit", "Предел", "Limit"], ["normal_past_wall", "Стена", "Wall"],
		["normal_mark_far", "После провала", "After a fail"],
		["normal_below_frontier", "Стоим ниже фронтира", "Standing below"],
		["normal_great", "Великий босс", "Great boss"], ["normal_five_digits", "Пять цифр", "Five digits"],
		"hover", "pressed", "focus",
	]]]],
	[18, "Плашки валют", "Currencies", [["currency_chip", "", "", 134, [
		["normal_gold", "Золото", "Gold"], ["normal_souls", "Души", "Souls"],
		["normal_crystals", "Кристаллы", "Crystals"], ["normal_abyss_shards", "Осколки Бездны", "Abyss shards"],
		["normal_trade_coins", "Торговые монеты", "Trade coins"], ["normal_icon_only", "Значок в гнезде", "Icon in socket"], "empty", "loading", "hover", "pressed", "focus", "disabled",
	]]]],
	[19, "Полосы", "Bars", [
		["health_bar", "Здоровье", "Health", 374,
			[["normal_full", "100 % · слабость и панцирь", "100% · weakness and shell"],
				["normal_low", "35 % · слабость", "35% · weakness"], "empty", "loading"]],
		["boss_health", "Здоровье босса", "Boss health", 362,
			[["normal_boss", "Босс", "Boss"], ["normal_great_boss", "Великий босс", "Great boss"],
				["normal_bare", "Без брони и таймера", "Without armor or timer"], "empty", "loading"]],
		["progress_line", "Прогресс", "Progress", 310,
			["normal_quarter", "normal_seventy", "normal_full", ["normal_no_limit", "Без Предела", "Without limit"],
				["normal_thin", "Тонкая", "Thin"], "empty", "loading"]],
		["boss_ability", "Способность босса", "Boss ability", 100, ["normal", "empty"]],
	]],
	[20, "Плашка силы", "Power plate", [["power_plate", "", "", 170,
		["normal", ["normal_long_number", "Длинное число", "Long number"], ["normal_squad", "Отряд · 112", "Squad · 112"],
			"empty", "loading", "hover", "pressed", "focus"]],
		["relic_plate", "Реликвии", "Relics", 280, ["normal", "empty", "hover", "pressed", "focus"]]]],
	[21, "Сообщения и летящие числа", "Messages and floating numbers", [
		["toast", "Сообщения", "Messages", 326, [
			["normal_reward", "Награда", "Reward"], ["normal_success", "Успех", "Success"],
			["normal_warning", "Предупреждение", "Warning"], ["normal_error", "Ошибка", "Error"],
			["normal_information", "Информация", "Information"], "empty"]],
		["number_label", "Летящие числа", "Floating numbers", 106, [
			["normal_hit", "Удар", "Hit"], ["normal_critical", "Крит", "Critical"],
			["normal_gold", "Золото", "Gold"], ["normal_souls", "Души", "Souls"], "empty"]],
		["chat_line", "Чат", "Chat", 222, [["normal", "", ""]]],
	]],
	[22, "Значки стихий", "Element badges", [["element_badge", "", "", 82, [
		["normal_fire", "Огонь", "Fire"], ["normal_ice", "Лёд", "Ice"], ["normal_neutral", "Нейтраль", "Neutral"], "empty",
	]]]],
	[23, "Рамки редкости", "Rarity frames", [["rarity_frame", "", "", 112, [
		"normal_common", "normal_uncommon", "normal_rare", "normal_epic", "normal_heroic",
		"normal_legendary", "normal_mythic", "normal_celestial", "normal_primordial",
		"normal_ascended", "normal_galactic", "loading", "empty",
	]]]],
	[24, "Карточка героя", "Hero card", [["card", "", "", 166, [
		["normal_common", "Обычный", "Common"], ["normal", "Эпический", "Epic"],
		["normal_legendary", "Легендарный", "Legendary"], ["normal_galactic", "Галактический", "Galactic"], "loading", "empty",
	]]]],
	[25, "Строка списка", "List row", [["list_row", "", "", 366, [
		["normal", "В строю", "In squad"], ["normal_hire", "Ждёт найма", "Awaiting recruitment"],
		["normal_wounded", "Ранен", "Wounded"], ["normal_navigate", "Переход", "Go to"],
		"hover", "pressed", "focus", "disabled", "loading",
	]]]],
	[26, "Окно", "Window", [
		["window", "Повышение ранга", "Rank up", 366,
			["normal", "empty", "loading", "disabled", "hover", "pressed", "focus",
				["normal_framed", "Окно экрана: шапка кита и своё содержимое", "Screen window: kit header and own content"]]],
		["title_banner", "Знамя заголовка", "Title banner", 366,
			[["normal", "С «×»", "With ×"], ["normal_plain", "Без «×»", "Without ×"],
				["normal_long", "Длинное название сжимается", "Long title shrinks"]]],
		["close_button", "Закрыть «×»", "Close «×»", 56, ["normal", "hover", "pressed", "focus", "disabled"]],
		["return_window", "Возвращение", "Return", 0, [["normal", "", ""]]],
	]],
	[27, "Режим и ставка боя", "Mode and battle stakes", [
		["mode_bar", "Полоса режима", "Mode bar", 366,
			["normal", ["empty", "Нет попыток", "No attempts"], "loading", "hover", "pressed", "focus"]],
		["stake_plate", "Ставка боя", "Battle stakes", 174, ["normal"]],
	]],
]


static func caption(group: String, item: Variant, locale: String) -> String:
	if (group == "step_button" and item in STEPS) or (group == "progress_line" and PROGRESS_VALUES.has(item)):
		return ""
	if item is Array:
		return item[1 if locale == "ru" else 2]
	if group == "rarity_frame" and item.begins_with("normal_"):
		return ""
	return STATE_COPY[item][int(locale == "en")]


static func make(group: String, id: String, locale: String) -> Control:
	var sample: Variant = SCENES[group].instantiate()
	var variant := id.trim_prefix("normal_")
	if sample.has_method("set_language"):
		sample.set_language(locale)
	match group:
		"state_marks":
			sample.count = 3
			sample.set_state(id)
		"button_primary", "button_secondary", "button_danger", "button_price":
			_button(sample, group, id, locale)
		"icon_button":
			sample.icon_texture = ScrollIcon
			sample.medallion_size_pt = int(variant) if variant.is_valid_int() else 56
			sample.accessibility_name = copy(locale, "Свиток", "Scroll")
			sample.disabled_reason = copy(locale, "Временно недоступно", "Temporarily unavailable")
			sample.unlock_condition = copy(locale, "Ур. 50", "Lv. 50")
			sample.set_state("normal" if variant.is_valid_int() else id)
			sample.get_node("Marks/CounterBadge").count = 3
		"skill_seal":
			sample.set_count(0 if id == "none_ready" else 3)
			sample.set_cooldown_progress(0.25)
			sample.set_state(id)
		"skill_panel":
			_skills(sample, id)
			# Область панели выше своей ширины: это раскладка телефона.
			return _stage(sample, Vector2(382, 180), Rect2(-4, SkillPanel.BOTTOM_PT - 220, 390, 400))
		"step_button":
			sample.set_step(maxi(0, STEPS.find(id)))
			sample.set_state(id if id not in STEPS else "normal")
		"tab":
			sample.set_label(copy(locale, "Отряд", "Squad"), locale)
			sample.counter_value = 2 if id == "notification" else 0
			sample.set_state(id)
		"stage_plate":
			_stage_plate(sample, id)
		"currency_chip":
			var currency := variant if variant in CURRENCIES else "crystals"
			sample.set_currency("market_coins" if currency == "trade_coins" else currency)
			sample.set_icon_only(variant == "icon_only")
			sample.set_amount([1230000, 2450, 180, 320, 15900][CURRENCIES.find(currency)])
			sample.set_state("normal" if id.begins_with("normal_") else id)
		"health_bar":
			sample.set_fraction(1.0 if variant == "full" else 0.35)
			sample.set_value_text("8.40M" if variant == "full" else "")
			sample.set_weakness({ "full": &"fire", "low": &"ice" }.get(variant, &""))
			sample.set_shell_points(12 if variant == "full" else 0)
			sample.set_state("normal" if id.begins_with("normal_") else id)
			return _stage(sample, Vector2(374, 38), Rect2(28, 0, 310, 24))
		"boss_health":
			var great := variant == "great_boss"
			var has_armor := variant in ["boss", "great_boss"]
			sample.set_fraction(0.72)
			sample.set_value_text("2.10B")
			sample.set_great(great)
			sample.set_armor(0.5, "450 / 900", has_armor)
			sample.set_timer(40 if great else 24, 1.0 if great else 0.8, has_armor)
			sample.set_state("normal" if id.begins_with("normal_") else id)
			var height: float = sample.get_minimum_size().y / Builder.UNITS_PER_PT
			return _stage(sample, Vector2(362 if great else 310, height), Rect2(0, 0, 310, height))
		"boss_ability":
			sample.set_remaining("6")
			sample.set_state(id)
			return _stage(sample, Vector2(36, 36), Rect2(0, 0, 36, 36))
		"progress_line":
			var fraction: float = PROGRESS_VALUES.get(id, {"no_limit": 0.25, "thin": 0.70}.get(variant, 0.0))
			sample.set_fraction(fraction)
			sample.set_value_text("%d %%" % roundi(100 * fraction) if PROGRESS_VALUES.has(id) else "")
			sample.set_limit_visible(variant != "no_limit")
			sample.set_thin(variant == "thin")
			sample.set_state("normal" if id.begins_with("normal_") else id)
			return _stage(sample, Vector2(310, 44), Rect2(0, 0, 150 if variant == "thin" else 310, 4 if variant == "thin" else 12))
		"power_plate":
			if variant == "squad":
				sample.surface = &"SquadPower"
				sample.clickable = false
				sample.set_values("120K", "")
				sample.set_state("normal")
				sample.name = "Sample"
				return sample
			sample.clickable = variant != "long_number"
			sample.set_values("999.9Q" if variant == "long_number" else "1.23B", "" if variant == "long_number" else "45.6M")
			sample.set_state("normal" if variant == "long_number" else id)
		"toast":
			if id == "empty":
				sample.set_message("")
				sample.set_state(&"empty")
			else:
				sample.set_type(&"info" if variant == "information" else StringName(variant))
				sample.set_message(TOAST_COPY[id][int(locale == "en")])
			sample.get_node("Content/Message").language = locale
		"number_label":
			if id == "empty":
				sample.set_state(&"empty")
			else:
				sample.set_kind(NUMBER_VALUES[id][0])
				sample.set_value(NUMBER_VALUES[id][1])
		"element_badge":
			return ElementSample.portrait_sample(sample, id)
		"rarity_frame":
			if id in ["loading", "empty"]:
				sample.set_state(id)
				return _stage(sample, Vector2(52, 52), Rect2(0, 0, 52, 52))
			sample.set_rarity(RANKS.find(variant) + 1)
			return RarityLadder.make_sample(sample, locale)
		"card":
			_card(sample, id, locale)
		"list_row":
			_list_row(sample, id, locale)
		"close_button":
			sample.set_locale(locale)
			sample.set_state(id)
			return _stage(sample, Vector2(48, 48), Rect2(0, 0, 48, 48))
		"title_banner":
			sample.language = locale
			sample.show_close = variant != "plain"
			sample.title = copy(locale, "Офлайн-доход", "Offline income")
			if variant == "long":
				sample.title = copy(locale, "Кристаллы: где взять и на что потратить", "Crystals: where to get and what to spend on")
			return _stage(sample, Vector2(366, 48), Rect2(0, 4, 366, 40))
		"relic_plate":
			sample.set_locale(locale)
			sample.set_values("−1.5%", copy(locale, "+4 с", "+4 s"))
			sample.set_state(id)
			return _stage(sample, Vector2(280, 44), Rect2(0, 0, 280, 44))
		"window" when id == "normal_framed":
			return _framed_window(sample, locale)
		"window":
			sample.focus_on_open = false
			sample.scrim = "off"
			sample.set_scrim_enabled(false)
			sample.set_state(&"normal" if id in ["hover", "pressed", "focus"] else id)
			return _stage(sample, Vector2(366, 176), Rect2(0, 0, 366, 176))
		"return_window":
			sample.use_theme_units()
			var inset := float(sample.get_theme_constant("small_gap", Builder.TOKEN_TYPE)) / Builder.UNITS_PER_PT
			return _stage(sample, Vector2(390 - 2 * inset, 844), Rect2(-inset, 0, 390, 844))
		"mode_bar":
			sample.set_mode({"ru": "Ежедневный босс · №37", "en": "Daily Boss · No. 37"})
			sample.set_attempts(0 if id == "empty" else 1, 5)
			if id == "loading":
				sample.set_state(&"loading")
		"stake_plate":
			sample.set_stake({"ru": "Победа: +1 ранг", "en": "Victory: +1 rank"},
				{"ru": "Поражение: −3 героя на 10 ч", "en": "Defeat: −3 heroes for 10 h"})
	sample.name = "Sample"
	return sample


static func finish(group: String, id: String, sample: Control) -> void:
	match group:
		"tab_bar":
			if id == "normal_locked":
				var bar_locale := str(sample.get("language"))
				sample.set_tab_locked(2, true, copy(bar_locale, "Скоро", "Coming soon"))
				sample.set_tab_locked(3, true, copy(bar_locale, "Скоро", "Coming soon"))
			sample.select_tab(0)
			sample.get_tab(0).counter_value = 2
			sample.get_tab(4).notification_dot = true
			sample.get_tab(4).set_state(&"notification")
		"skill_seal":
			if id == "boss_pulse":
				sample.set_pulse_time(0.6)
		"window":
			if id in ["hover", "pressed", "focus"]:
				_show_button_state(sample.get_node("Component/" + WINDOW_CONFIRM), id)
		"return_window":
			var preview := sample.get_node("Component") as Control
			preview.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			preview.position.x = -sample.get_theme_constant("small_gap", Builder.TOKEN_TYPE)
			preview.size = Vector2(390, 844) * Builder.UNITS_PER_PT
			# WindowPrimary даёт подписи шрифт. Рамку уже рисует сама кнопка.
			var caption := preview.get_node(RETURN_CAPTION) as Label
			caption.add_theme_stylebox_override(&"normal", StyleBoxEmpty.new())
		"skill_panel_cell":
			var cell := sample as SkillCell
			var locale := (sample.get_parent().get_child(0) as Label).language
			cell.set_skill({"id": "mark_barrage", "icon": SkillCell.PALM,
				"ru": "Шквал меток", "en": "Mark Barrage", "state": id}, locale)
		"mode_bar":
			if id in ["hover", "pressed", "focus"]:
				sample.get_node("back").set_state(id)


static func copy(locale: String, ru: String, en: String) -> String:
	return en if locale == "en" else ru


static func _button(sample: Variant, group: String, id: String, locale: String) -> void:
	var labels := {
		"button_primary": ["Нанять", "Hire"], "button_secondary": ["Подробнее", "Details"],
		"button_danger": ["Удалить", "Delete"], "button_price": ["Нанять", "Hire"],
	}
	sample.set_label(labels[group][int(locale == "en")])
	if id == "normal_back":
		sample.set_label(copy(locale, "Назад", "Back"))
		sample.leading_glyph = "back"
		id = "normal"
	sample.unlock_condition = copy(locale, "Ур. 50", "Lv. 50")
	sample.disabled_reason = copy(locale, "Временно недоступно", "Temporarily unavailable")
	if group in ["button_primary", "button_price"]:
		sample.set_price(copy(locale, "1,25K", "1.25K"))
	if group == "button_price":
		sample.frame_height_pt = 44
	sample.set_state(id)


static func _skills(sample: Variant, id: String) -> void:
	sample.set_expanded(true)
	sample.set_cooldown_progress(0.25)
	var skills: Array[Dictionary] = []
	if id == "mixed":
		for i in 3:
			var entry: Array = SKILLS[i]
			skills.append({"id": entry[0], "ru": entry[1], "en": entry[2],
				"icon": load("res://assets/ui/icons/skill_%s.png" % entry[0]),
				"state": [&"normal", &"disabled", &"selected"][i],
				"progress": 0.72, "ru_time": "12м", "en_time": "12m"})
	sample.set_skills(skills)


static func _stage(sample: Control, footprint: Vector2, frame: Rect2) -> Control:
	var wrapper := Control.new()
	wrapper.name = "Sample"
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrapper.custom_minimum_size = footprint * Builder.UNITS_PER_PT
	sample.name = "Component"
	wrapper.add_child(sample)
	sample.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	sample.position = frame.position * Builder.UNITS_PER_PT
	sample.size = frame.size * Builder.UNITS_PER_PT
	return wrapper


static func _stage_plate(sample: Variant, id: String) -> void:
	match id:
		"normal_forward", "selected_stand":
			sample.set_track(-1, false)
			sample.set_state(&"selected" if id == "selected_stand" else &"normal")
		# Дорожка пяти этапов; плашка только показывает (Св-103).
		"normal_path":
			sample.set_stage(67)
			sample.set_enemies(10, 4, 0, 70, &"stage")
		"normal_boss":
			sample.set_stage(70)
			sample.set_boss(true)
		"normal_limit", "normal_past_wall":
			var limit := id == "normal_limit"
			sample.set_stage(99 if limit else 124)
			sample.set_enemies(10, 6, 0, 100 if limit else 125, &"limit" if limit else &"wall")
		"normal_mark_far":
			sample.set_stage(69)
			sample.set_state(&"selected")
			sample.set_enemies(10, 3, 0, 70, &"stage")
		"normal_below_frontier":
			sample.set_stage(63)
			sample.set_state(&"selected")
			sample.set_enemies(10, 2, 7, 65, &"passed")
		"normal_great":
			sample.set_stage(150)
			sample.set_boss_kind(&"great")
		"normal_five_digits":
			sample.set_stage(12343)
			sample.set_enemies(10, 5, 0, 12345, &"stage")
		_:
			sample.set_state(id)


static func _card(sample: Variant, id: String, locale: String) -> void:
	sample.set_rarity({"normal_common": 1, "normal_legendary": 6, "normal_galactic": 11, "empty": 1}.get(id, 4))
	sample.set_tier(4)
	sample.set_level(45)
	sample.set_element({"normal_common": &"neutral", "normal_legendary": &"ice", "empty": &"neutral"}.get(id, &"fire"))
	sample.set_hero_name(copy(locale, "Варен", "Varen"))
	sample.set_state({"loading": Card.State.LOADING, "empty": Card.State.EMPTY}.get(id, Card.State.NORMAL))


static func _list_row(sample: Variant, id: String, locale: String) -> void:
	sample.variant = {"normal_hire": Row.RowVariant.HIRE, "normal_wounded": Row.RowVariant.WOUNDED}.get(id, Row.RowVariant.ACTIVE)
	sample.set_title(copy(locale, "Варен", "Varen"))
	sample.set_rarity(4)
	sample.set_element(&"fire")
	sample.set_portrait(Portrait)
	sample.set_level(45)
	sample.set_action_text({"normal_hire": "50", "normal_wounded": "8", "normal_navigate": copy(locale, "Перейти", "Go")}.get(id, "1.25K"))
	sample.action_arrow = id == "normal_navigate"
	sample.power_text = "" if id == "normal_navigate" else "120K → +9.4K"
	if id == "normal_navigate":
		sample.state_detail = copy(locale, "Этап 125 · Великий босс", "Stage 125 · Great boss")
	sample.ability_progress = 0.72
	sample.set_state({"hover": Row.State.HOVER, "pressed": Row.State.PRESSED, "focus": Row.State.FOCUS,
		"disabled": Row.State.DISABLED, "loading": Row.State.LOADING}.get(id, Row.State.NORMAL),
		copy(locale, "6 ч", "6 h") if id == "normal_wounded" else "")


static func _show_button_state(button: Button, id: String) -> void:
	var style: StyleBox = button.get_theme_stylebox(id)
	if id == "focus":
		# Кромка темы поверх штатной рамки, без захвата клавиатурного фокуса страницы.
		var edge := Panel.new()
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		edge.add_theme_stylebox_override(&"panel", style)
		button.add_child(edge)
		edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	elif id == "pressed":
		button.toggle_mode = true
		button.set_pressed_no_signal(true)
	else:
		button.add_theme_stylebox_override(&"normal", style)


## Окно экрана на ките: своё содержимое в теле, шапка-знамя и «×» кита сохраняются (show_header).
static func _framed_window(sample: Variant, locale: String) -> Control:
	sample.focus_on_open = false
	sample.full_screen = true
	sample.show_header = true
	var content := VBoxContainer.new()
	content.name = "Content"
	var label := Label.new()
	label.theme_type_variation = &"WindowMessage"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = copy(locale, "Этап 50 · Учтено 24 ч из 168 ч", "Stage 50 · Counted 24 h of 168 h")
	label.language = locale
	content.add_child(label)
	var plate := PanelContainer.new()
	plate.theme_type_variation = &"SlatePanel"
	plate.custom_minimum_size.y = 64 * Builder.UNITS_PER_PT
	content.add_child(plate)
	sample.add_child(content)
	sample.set_title(copy(locale, "Офлайн-доход", "Offline income"))
	return _stage(sample, Vector2(366, 200), Rect2(0, 0, 366, 200))
