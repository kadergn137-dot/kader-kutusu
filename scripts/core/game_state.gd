extends RefCounted
## Oyun kuralları. Görüntüden bağımsızdır.

const Banker := preload("res://scripts/core/banker.gd")

const PRIZES: Array[int] = [
	1, 5, 10, 25, 50, 100, 250, 500, 1000, 2500, 5000, 10000, 25000,
	50000, 75000, 100000, 150000, 200000, 300000, 400000, 500000,
	750000, 1000000, 1500000, 2500000, 5000000,
]
## Bu ödüller kutudan çıkarsa paranın yanında hediye de kazanılır (çeviri anahtarı).
const GIFTS := {1: "GIFT_HOLIDAY", 25000: "GIFT_COFFEE"}
const ROUNDS: Array[int] = [6, 5, 4, 3, 2, 1, 1, 1, 1]

enum Phase { PICK_OWN, OPENING, OFFER, SWAP, ENDED }

var phase := Phase.PICK_OWN
var amounts := {}  # kutu numarası -> ödül
var opened: Array[int] = []
var own_box := 0
var round_index := 0
var left_to_open := 0
var offer := 0
var winnings := 0
var accepted_deal := false
var rng := RandomNumberGenerator.new()


func _init(seed_value: int = -1) -> void:
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	var pool := PRIZES.duplicate()
	for number in range(1, PRIZES.size() + 1):
		amounts[number] = pool.pop_at(rng.randi_range(0, pool.size() - 1))


func choose_box(number: int) -> bool:
	if not amounts.has(number) or opened.has(number):
		return false
	if phase == Phase.PICK_OWN:
		own_box = number
		left_to_open = ROUNDS[0]
		phase = Phase.OPENING
		return true
	if phase != Phase.OPENING or number == own_box:
		return false
	opened.append(number)
	left_to_open -= 1
	if left_to_open == 0:
		offer = Banker.make_offer(remaining_amounts(), round_index, rng)
		phase = Phase.OFFER
	return true


func answer_offer(deal: bool) -> void:
	if phase != Phase.OFFER:
		return
	if deal:
		accepted_deal = true
		winnings = offer
		phase = Phase.ENDED
	elif round_index < ROUNDS.size() - 1:
		round_index += 1
		left_to_open = ROUNDS[round_index]
		phase = Phase.OPENING
	else:
		phase = Phase.SWAP


func answer_swap(swap: bool) -> void:
	if phase != Phase.SWAP:
		return
	if swap:
		own_box = other_box()
	winnings = amounts[own_box]
	phase = Phase.ENDED


## Finalde oyuncununki dışında kalan tek kutu.
func other_box() -> int:
	for number: int in amounts:
		if number != own_box and not opened.has(number):
			return number
	return 0


## Henüz açılmamış ödüller (oyuncunun kutusu dahil).
func remaining_amounts() -> Array[int]:
	var result: Array[int] = []
	for number: int in amounts:
		if not opened.has(number):
			result.append(amounts[number])
	return result
