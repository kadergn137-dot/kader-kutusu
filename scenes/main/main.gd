extends Node3D
## Oyun kurallarını (GameState) kutulara ve arayüze bağlar.

const GameState := preload("res://scripts/core/game_state.gd")
const PrizeColors := preload("res://scripts/core/prize_colors.gd")
const Sound := preload("res://scripts/managers/sound.gd")
const PrizeBox := preload("res://scripts/studio/prize_box.gd")
const Hud := preload("res://scripts/ui/hud.gd")
const Studio := preload("res://scripts/studio/studio.gd")
const ROW_SIZES: Array[int] = [7, 7, 6, 6]

var _game: GameState
var _boxes := {}
var _hud: Hud
var _studio: Studio
var _sound: Sound
var _ringing := false
var _end_key := ""


func _ready() -> void:
	get_viewport().physics_object_picking = true
	TranslationServer.set_locale("tr")
	_sound = Sound.new()
	add_child(_sound)
	_studio = Studio.new()
	add_child(_studio)
	_hud = Hud.new()
	add_child(_hud)
	_hud.answered.connect(_on_answered)
	_hud.restart_pressed.connect(_new_game)
	_hud.language_pressed.connect(_toggle_language)
	_new_game()


func _new_game() -> void:
	_game = GameState.new()
	_end_key = ""
	for box: Node in _boxes.values():
		box.queue_free()
	_boxes.clear()
	var number := 1
	for row in ROW_SIZES.size():
		for column in ROW_SIZES[row]:
			var box := PrizeBox.new()
			box.number = number
			# Sol üstten sağ alta 1..26; arka sıra daha yüksekte.
			box.position = Vector3((column - (ROW_SIZES[row] - 1) / 2.0) * 1.05, (3 - row) * 0.85, row * 0.75)
			box.clicked.connect(_on_box_clicked)
			add_child(box)
			_boxes[number] = box
			number += 1
	_hud.hide_dialog()
	_refresh()


func _on_box_clicked(number: int) -> void:
	var picking_own := _game.phase == GameState.Phase.PICK_OWN
	if not _game.choose_box(number):
		return
	if picking_own:
		_boxes[number].mark_as_own(true)
	else:
		_boxes[number].open(_money(_game.amounts[number]), PrizeColors.color(_game.amounts[number]))
		var good: bool = _game.amounts[number] < 100000
		_studio.react(good)
		_sound.play("cheer" if good else "aww")
	if _game.phase == GameState.Phase.OFFER:
		_call_banker()
	else:
		_refresh()


## Telefon çalar, teklif zil bitince görünür.
func _call_banker() -> void:
	_ringing = true
	_refresh()
	# Önce açılan kutunun tepkisi duyulsun.
	await get_tree().create_timer(1.6).timeout
	_sound.play("ring")
	await get_tree().create_timer(2.4).timeout
	_ringing = false
	_refresh()


func _on_answered(yes: bool) -> void:
	_hud.hide_dialog()
	if _game.phase == GameState.Phase.OFFER:
		_game.answer_offer(yes)
		if _game.phase == GameState.Phase.ENDED:
			_end_key = "END_DEAL"
	elif _game.phase == GameState.Phase.SWAP:
		var other := _game.other_box()
		var own := _game.own_box
		_game.answer_swap(yes)
		if yes:
			_boxes[own].mark_as_own(false)
			_boxes[other].mark_as_own(true)
		_end_key = "END_BOX"
	if _game.phase == GameState.Phase.ENDED:
		# Kalan bütün kutuları açıp sonucu göster.
		for number: int in _boxes:
			if not _game.opened.has(number):
				_boxes[number].open(_money(_game.amounts[number]), PrizeColors.color(_game.amounts[number]))
	_refresh()


func _refresh() -> void:
	_hud.update_prizes(_game.remaining_amounts(), _money)
	match _game.phase:
		GameState.Phase.PICK_OWN:
			_hud.set_message(tr("MSG_PICK_OWN"))
		GameState.Phase.OPENING:
			_hud.set_message(tr("MSG_OPEN").format([_game.own_box, _game.left_to_open]))
		GameState.Phase.OFFER:
			_hud.set_message(tr("MSG_BANKER"))
			if not _ringing:
				_hud.ask(tr("MSG_OFFER").format([_money(_game.offer)]), "BTN_DEAL", "BTN_NO_DEAL")
		GameState.Phase.SWAP:
			_hud.set_message(tr("MSG_FINAL"))
			_hud.ask(tr("MSG_SWAP").format([_game.own_box, _game.other_box()]), "BTN_SWAP", "BTN_KEEP")
		GameState.Phase.ENDED:
			_hud.set_message(tr("MSG_END"))
			var text := tr(_end_key).format([
				_money(_game.winnings), _game.own_box, _money(_game.amounts[_game.own_box])])
			var own_amount: int = _game.amounts[_game.own_box]
			if not _game.accepted_deal and GameState.GIFTS.has(own_amount):
				text += "\n" + tr("MSG_GIFT").format([tr(GameState.GIFTS[own_amount])])
			_hud.show_end(text)


func _money(amount: int) -> String:
	var separator := "." if TranslationServer.get_locale().begins_with("tr") else ","
	var digits := str(amount)
	var result := ""
	while digits.length() > 3:
		result = separator + digits.right(3) + result
		digits = digits.left(-3)
	return "₺" + digits + result


func _toggle_language() -> void:
	var next := "en" if TranslationServer.get_locale().begins_with("tr") else "tr"
	TranslationServer.set_locale(next)
	for number: int in _boxes:
		if _game.opened.has(number) or _game.phase == GameState.Phase.ENDED:
			_boxes[number].open(_money(_game.amounts[number]), PrizeColors.color(_game.amounts[number]))
	_refresh()
