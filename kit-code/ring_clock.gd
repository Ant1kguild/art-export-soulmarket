extends RefCounted
## Плавное кольцо по времени (Св-82): сервер даёт остаток целыми секундами, кольцо между ними идёт само.
## Значение 0..1 и скорость в долях в секунду (минус — убывает). Новый отсчёт, близкий к ожидаемому, якорь не сдвигает:
## кольцо не дёргается раз в секунду. Целый остаток — округление вверх, поэтому якорь смещён на полсекунды.

const TOLERANCE_S := 1.25

var _value := 0.0
var _rate := 0.0
var _at_ms := 0
var _has := false


func set_target(value: float, rate: float, now_ms: int) -> void:
	var corrected := clampf(value + rate * 0.5, 0.0, 1.0)
	if _has and rate != 0.0 and signf(rate) == signf(_rate) \
			and absf(at(now_ms) - corrected) <= TOLERANCE_S * absf(rate):
		_rate = rate
		return
	_value = corrected
	_rate = rate
	_at_ms = now_ms
	_has = true


func reset() -> void:
	_has = false
	_rate = 0.0


func is_running() -> bool:
	return _has and _rate != 0.0


func at(now_ms: int) -> float:
	if not _has:
		return 0.0
	return clampf(_value + _rate * float(now_ms - _at_ms) / 1000.0, 0.0, 1.0)
