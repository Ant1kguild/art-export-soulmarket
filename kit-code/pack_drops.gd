## Итог вскрытия или жертвы жетонами (Р-7, shop.md §5.1 и §6): до девяти выпадений — жетоны лицом вверх, целые герои
## крупнее и выше; десять и больше — итог сгруппирован по героям. Один компонент для вскрытия и алтаря.
## Выпадение — как в ответе POST /core/packs/open: {kind, hero_id, grant: {shards, shards_added, created?}, guaranteed?}.
extends VBoxContainer

signal hero_pressed(hero_id: String)
signal token_flipped

const ArtResolver := preload("res://core/art_resolver.gd")
const CoreHeroes := preload("res://core/core_heroes.gd")
const Frame := preload("res://ui/kit/window_frame.gd")
const Locale := preload("res://core/locale.gd")
const Money := preload("res://ui/kit/money.gd")
const PackToken := preload("res://ui/kit/pack_token.gd")
const RowScene := preload("res://ui/kit/list_row.tscn")
const Showcase := preload("res://core/pack_showcase.gd")
const COLUMNS := 4
const GAP_PT := 6.0
## Жетон уже этого не бывает: имя и «+N» в нём остаются читаемыми (не мельче 11 pt). Колонок столько, сколько влезает.
const MIN_TOKEN_PT := 100.0
## Целый герой в итоге — крупный жетон, в полтора раза шире обычного.
const BIG_RATIO := 1.5
## Доли ширины содержимого для одного, двух и трёх жетонов: жетон на пустом окне не теряется.
const SOLO_SHARE := {1: 0.62, 2: 0.45, 3: 0.3}

var tokens: Array[Control] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	add_theme_constant_override("separation", roundi(8.0 * Frame.UNIT))


## Сколько жетонов в ряд при ширине содержимого окна: от двух до четырёх, каждый не уже MIN_TOKEN_PT.
static func columns_for(content_pt: float) -> int:
	return clampi(floori((content_pt + GAP_PT) / (MIN_TOKEN_PT + GAP_PT)), 2, COLUMNS)


## Ширина жетона в pt по ширине содержимого окна и числу колонок.
static func token_width_pt(content_pt: float, columns := COLUMNS) -> float:
	return floorf((content_pt - GAP_PT * float(columns - 1)) / float(columns))


## Ширина жетона для n выпадений: до трёх — доля окна, дальше — по колонкам.
static func width_for(count: int, content_pt: float) -> float:
	if SOLO_SHARE.has(count):
		return floorf(content_pt * float(SOLO_SHARE[count]))
	return token_width_pt(content_pt, columns_for(content_pt))


## Жетоны рубашкой вверх в порядке выпадения: переворот касанием.
func show_reveal(drops: Array, content_pt: float) -> void:
	_clear()
	var grid := _flow()
	# Рубашки без текста: после девяти выпадений ряд плотнее, четыре в ряд.
	var width := token_width_pt(content_pt) if drops.size() > 9 else width_for(drops.size(), content_pt)
	for drop: Dictionary in drops:
		var token := _token(drop, width)
		grid.add_child(token)
		tokens.append(token)
		token.flipped.connect(token_flipped.emit)
	add_child(grid)


## Итог: жетонами лицом вверх до девяти выпадений, иначе строками по героям.
func show_result(drops: Array, content_pt: float) -> void:
	_clear()
	if Showcase.result_grouped(drops.size()):
		_grouped(drops, content_pt)
	else:
		_tokens(drops, content_pt)


func _clear() -> void:
	tokens.clear()
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()


func _tokens(drops: Array, content_pt: float) -> void:
	var width := width_for(drops.size(), content_pt)
	var big_width := minf(width * BIG_RATIO, floorf((content_pt - GAP_PT) * 0.5) - 10.0) if drops.size() > 3 else width
	var big := _flow()
	var guaranteed := false
	for drop: Dictionary in drops:
		if drop.kind != "hero":
			continue
		var token := _token(drop, big_width)
		big.add_child(token)
		token.reveal(false)
		guaranteed = guaranteed or bool(drop.get("guaranteed", false))
	if big.get_child_count() > 0:
		add_child(big)
	else:
		big.free()
	if guaranteed:
		add_child(_guarantee_ribbon())
	var grid := _flow()
	for drop: Dictionary in drops:
		if drop.kind != "hero":
			var token := _token(drop, width)
			grid.add_child(token)
			token.reveal(false)
	if grid.get_child_count() > 0:
		add_child(grid)
	else:
		grid.free()


func _grouped(drops: Array, content_pt: float) -> void:
	var entries := Showcase.group_drops(drops)
	# Целые герои — крупные жетоны сверху (Р-7), осколки — строками под ними.
	var big := _flow()
	var big_width := minf(token_width_pt(content_pt, columns_for(content_pt)) * BIG_RATIO, floorf((content_pt - GAP_PT) * 0.5) - 10.0)
	for entry: Dictionary in entries:
		if not entry.whole:
			continue
		var pseudo := {"kind": "hero", "hero_id": entry.hero_id, "grant": {
			"shards": entry.stock, "shards_added": entry.added, "created": {} if entry.created else null}}
		var token := _token(pseudo, big_width)
		var model := _model(pseudo)
		model["count"] = entry.count
		token.set_model(model)
		big.add_child(token)
		token.reveal(false)
	if big.get_child_count() > 0:
		add_child(big)
	else:
		big.free()
	for entry: Dictionary in entries:
		if entry.whole:
			continue
		var hero := CoreHeroes.find_hero(str(entry.hero_id))
		var copy := PackedStringArray()
		if entry.whole:
			copy.append(Locale.tr_key("pack_opening.new_hero" if entry.created else "pack_opening.duplicate"))
		if entry.count > 1:
			copy.append("×%d" % entry.count)
		var required := int(hero.get("shards", 0))
		if not entry.created and required > 0 and int(entry.stock) < required:
			copy.append("%d/%d" % [int(entry.stock), required])
		var row := RowScene.instantiate() as Control
		row.title = hero.get("text", {}).get(Locale.get_language(), {}).get("name", str(entry.hero_id))
		row.description = "\n".join(copy)
		row.show_element = false
		row.show_action = false
		row.opens_preview = not entry.created and not hero.is_empty() and int(entry.stock) > 0
		row.focus_mode = Control.FOCUS_ALL if row.opens_preview else Control.FOCUS_NONE
		add_child(row)
		var path := ArtResolver.hero_portrait_path(hero) if not hero.is_empty() else ""
		row.set_portrait(load(path) as Texture2D if not path.is_empty() else null)
		if not entry.created:
			var amount := Money.new()
			amount.size_pt = 13
			amount.alignment = BoxContainer.ALIGNMENT_BEGIN
			amount.kind = Money.Kind.REWARD
			amount.set_money("+%d" % int(entry.added), "hero_shards")
			row.add_detail(amount)
		if row.opens_preview:
			row.pressed.connect(hero_pressed.emit.bind(str(entry.hero_id)))


func _token(drop: Dictionary, width_pt: float) -> Control:
	var token := PackToken.new()
	token.set_slot_width_pt(width_pt)
	token.set_model(_model(drop))
	token.pressed.connect(_token_pressed.bind(drop, token))
	return token


func _token_pressed(drop: Dictionary, token: Control) -> void:
	if token.is_revealed() and not drop.grant.get("created") is Dictionary and int(drop.grant.shards) > 0:
		hero_pressed.emit(str(drop.hero_id))


static func _model(drop: Dictionary) -> Dictionary:
	var hero := CoreHeroes.find_hero(str(drop.hero_id))
	var grant: Dictionary = drop.grant
	return {
		"hero_id": drop.hero_id, "whole": drop.kind == "hero", "created": grant.get("created") is Dictionary,
		"added": int(grant.get("shards_added", 0)), "stock": int(grant.get("shards", 0)),
		"required": int(hero.get("shards", 0)) if int(grant.get("shards", 0)) > 0 else 0,
		"guaranteed": bool(drop.get("guaranteed", false)),
	}


## Ряд жетонов с переносом строк по ширине окна, по центру.
func _flow() -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", roundi(GAP_PT * Frame.UNIT))
	flow.add_theme_constant_override("v_separation", roundi(GAP_PT * Frame.UNIT))
	return flow


func _guarantee_ribbon() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var icon := TextureRect.new()
	icon.texture = load("res://assets/ui/icons/badge_guarantee_2x.png") as Texture2D
	icon.custom_minimum_size = Vector2.ONE * 20.0 * Frame.UNIT
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(icon)
	var label := Label.new()
	label.theme_type_variation = &"WindowMessage"
	label.text = Locale.tr_key("pack_opening.guaranteed")
	row.add_child(label)
	return row
