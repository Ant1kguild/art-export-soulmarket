extends RefCounted
## Рост числа при начислении (Св-83, №40): 0,45 с в логарифмическом пространстве, не чаще 30 раз в секунду.
## Компонент держит только числа: BigNum-операции идут при старте и на каждом шаге 30 Гц, не на каждом кадре.
## Окончательное число задаёт вызывающий: после `done` он показывает точную строку сервера.

const BigNum := preload("res://core/bignum.gd")

const DURATION_S := 0.45
const STEP_S := 1.0 / 30.0
## До этого порядка число собирается обычным целым, выше — мантиссой из семи цифр и порядком.
const PLAIN_ORDER := 15

var running := false
var _from_log := 0.0
var _to_log := 0.0
var _to: Dictionary = {}
var _from: Dictionary = {}
var _start_s := 0.0
var _next_s := 0.0
var _last: Dictionary = {}


## Любое значение, которое понимает BigNum ({m, e} или строка); пустой словарь — нечисло.
static func to_big(value: Variant) -> Dictionary:
	var big: Dictionary = BigNum.normalize(value.get("m"), value.get("e")) if value is Dictionary and not value.has("error") \
		else BigNum.from_string(value)
	return {} if BigNum.is_error(big) else big


## Начинает рост от `from_value` к `to_value`. Ложь — рост не нужен (число не растёт или не число).
func start(from_value: Variant, to_value: Variant, now_s: float) -> bool:
	running = false
	var from_big := to_big(from_value)
	var to_value_big := to_big(to_value)
	if from_big.is_empty() or to_value_big.is_empty():
		return false
	if int(BigNum.compare(to_value_big, from_big)) <= 0 or int(BigNum.compare(from_big, BigNum.from_int(0))) < 0:
		return false
	_from = from_big
	_to = to_value_big
	var floor_value: Dictionary = from_big if int(BigNum.compare(from_big, BigNum.from_int(1))) >= 0 else BigNum.from_int(1)
	_from_log = float(BigNum.log10(floor_value))
	_to_log = float(BigNum.log10(to_value_big))
	_start_s = now_s
	_next_s = now_s
	_last = from_big
	running = true
	return true


## Следующее значение, если подошёл срок шага; пустой словарь — между шагами менять текст рано.
## На последнем шаге возвращает точное `to` и снимает `running`.
func sample(now_s: float) -> Dictionary:
	if not running:
		return {}
	var progress := clampf((now_s - _start_s) / DURATION_S, 0.0, 1.0)
	if progress >= 1.0:
		running = false
		_last = _to
		return _to
	if now_s < _next_s:
		return {}
	_next_s = now_s + STEP_S
	var eased := 1.0 - pow(1.0 - progress, 3.0)
	_last = _at(lerpf(_from_log, _to_log, eased))
	return _last


## Последнее показанное значение: от него начинается следующий рост, если число выросло ещё раз.
func current() -> Dictionary:
	return _last


func stop() -> void:
	running = false


func _at(log_value: float) -> Dictionary:
	var order := floori(log_value)
	var value: Dictionary
	if order < PLAIN_ORDER:
		value = BigNum.from_int(int(round(pow(10.0, log_value))))
	else:
		var digits := int(round(pow(10.0, log_value - order) * 1000000.0))
		value = BigNum.normalize(str(digits), order - 6)
	if BigNum.is_error(value) or int(BigNum.compare(value, _from)) < 0:
		return _from
	if int(BigNum.compare(value, _to)) > 0:
		return _to
	return value
