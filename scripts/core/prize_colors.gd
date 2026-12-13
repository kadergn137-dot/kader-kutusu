extends RefCounted
## Ödül grubu: 0 mavi (küçük), 1 sarı (orta), 2 kırmızı (büyük).

const COLORS: Array[Color] = [Color(0.1, 0.35, 0.95), Color(1.0, 0.75, 0.1), Color(0.85, 0.08, 0.1)]


static func group(amount: int) -> int:
	if amount <= 10000:
		return 0
	return 1 if amount <= 500000 else 2


static func color(amount: int) -> Color:
	return COLORS[group(amount)]
