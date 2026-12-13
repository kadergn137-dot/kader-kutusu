extends RefCounted
## Teklif = kalan ödüllerin ortalaması x tur katsayısı x küçük rastgelelik.

const FACTORS: Array[float] = [0.12, 0.2, 0.3, 0.4, 0.52, 0.64, 0.76, 0.88, 0.98]


static func make_offer(remaining: Array[int], round_index: int, rng: RandomNumberGenerator) -> int:
	var total := 0
	for amount in remaining:
		total += amount
	var raw := float(total) / remaining.size() * FACTORS[round_index] * rng.randf_range(0.92, 1.08)
	return _round_nicely(raw)


## İki anlamlı basamağa yuvarlar (ör. 123456 -> 120000).
static func _round_nicely(value: float) -> int:
	if value < 100.0:
		return maxi(1, roundi(value))
	var step := pow(10.0, floorf(log(value) / log(10.0)) - 1.0)
	return roundi(roundf(value / step) * step)
