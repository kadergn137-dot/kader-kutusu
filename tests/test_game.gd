extends SceneTree
## Çalıştırma: godot --headless --path . -s tests/test_game.gd

const GameState := preload("res://scripts/core/game_state.gd")

var _failed := 0


func _init() -> void:
	for seed_value in 300:
		_play(seed_value)
	print("TEST: 300 oyun, hata sayısı = %d" % _failed)
	quit(1 if _failed else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failed += 1
		printerr("HATA: " + what)


func _play(seed_value: int) -> void:
	var game := GameState.new(seed_value)
	var values := game.amounts.values()
	values.sort()
	_check(values == Array(GameState.PRIZES), "her ödül bir kez dağıtılmalı")
	var deal_round := seed_value % 10  # 9 = hiç kabul etme
	_check(game.choose_box(1 + seed_value % 26), "kutu seçimi")
	_check(not game.choose_box(game.own_box), "kendi kutun açılamaz")
	var offers := 0
	while game.phase != GameState.Phase.ENDED:
		match game.phase:
			GameState.Phase.OPENING:
				_check(game.choose_box(game.rng.randi_range(1, 26)) or true, "")
			GameState.Phase.OFFER:
				offers += 1
				_check(game.offer > 0 and game.offer <= 5500000, "teklif aralığı")
				game.answer_offer(game.round_index == deal_round)
			GameState.Phase.SWAP:
				_check(offers == 9 and game.opened.size() == 24, "9 tur, 24 kutu")
				var other := game.other_box()
				var own := game.own_box
				var swap := seed_value % 2 == 0
				game.answer_swap(swap)
				_check(game.own_box == (other if swap else own), "değiştirme")
				_check(game.winnings == game.amounts[game.own_box], "kazanç")
	if deal_round < 9:
		_check(game.accepted_deal and game.winnings == game.offer, "teklif kabulü")
