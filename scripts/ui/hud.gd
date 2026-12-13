extends CanvasLayer
## Ödül tablosu, bilgi satırı ve soru penceresi. Metinler strings.csv'den gelir.

const PrizeColors := preload("res://scripts/core/prize_colors.gd")

signal answered(yes: bool)
signal restart_pressed
signal language_pressed

var _message: Label
var _prize_rows := {}  # ödül -> [kutu stili, yazı]
var _dialog: PanelContainer
var _dialog_text: Label
var _yes: Button
var _no: Button
var _language: Button


func _ready() -> void:
	var prizes: Array[int] = preload("res://scripts/core/game_state.gd").PRIZES
	_build_column(prizes.slice(0, 13), false)
	_build_column(prizes.slice(13), true)

	_message = _make_label(28)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.add_theme_constant_override("outline_size", 10)
	_message.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(_message)
	_message.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_message.offset_left = 40
	_message.offset_right = -40
	_message.offset_top = 16

	_language = _make_button("")
	_language.add_theme_font_size_override("font_size", 22)
	_language.custom_minimum_size = Vector2(80, 44)
	add_child(_language)
	_language.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 6)
	_language.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_language.pressed.connect(func() -> void: language_pressed.emit())

	_dialog = PanelContainer.new()
	add_child(_dialog)
	_dialog.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_dialog.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_dialog.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_dialog.offset_bottom = -20
	var column := VBoxContainer.new()
	_dialog.add_child(column)
	_dialog_text = _make_label(30)
	_dialog_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_dialog_text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 40)
	column.add_child(row)
	_yes = _make_button("")
	_no = _make_button("")
	row.add_child(_yes)
	row.add_child(_no)
	_yes.pressed.connect(_on_answer.bind(true))
	_no.pressed.connect(_on_answer.bind(false))
	_dialog.hide()


func set_message(text: String) -> void:
	_message.text = text
	_language.text = "EN" if TranslationServer.get_locale().begins_with("tr") else "TR"


func update_prizes(remaining: Array[int], format: Callable) -> void:
	for amount: int in _prize_rows:
		var style: StyleBoxFlat = _prize_rows[amount][0]
		var label: Label = _prize_rows[amount][1]
		var alive := remaining.has(amount)
		var color := PrizeColors.color(amount) if alive else Color(0.08, 0.09, 0.16, 0.85)
		style.bg_color = color
		style.border_color = color.lightened(0.35) if alive else Color(0.2, 0.22, 0.32)
		label.text = format.call(amount)
		var gift: bool = preload("res://scripts/core/game_state.gd").GIFTS.has(amount)
		if gift:
			label.text = tr("GIFT_TAG") + "  " + label.text
		label.add_theme_font_size_override("font_size", 21 if gift else 27)
		label.modulate = Color.WHITE if alive else Color(1, 1, 1, 0.25)


func ask(text: String, yes_key: String, no_key: String) -> void:
	_dialog_text.text = text
	_yes.text = tr(yes_key)
	_no.text = tr(no_key)
	_no.show()
	_dialog.show()


func show_end(text: String) -> void:
	_dialog_text.text = text
	_yes.text = tr("BTN_AGAIN")
	_no.hide()
	_dialog.show()


func hide_dialog() -> void:
	_dialog.hide()


func _on_answer(yes: bool) -> void:
	if _no.visible:
		answered.emit(yes)
	else:
		restart_pressed.emit()


## Televizyondaki gibi kenarlarda renkli ödül şeritleri.
func _build_column(amounts: Array[int], right: bool) -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	for amount in amounts:
		var style := StyleBoxFlat.new()
		style.set_border_width_all(2)
		style.set_corner_radius_all(3)
		style.content_margin_right = 14
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(196, 43)
		panel.add_theme_stylebox_override("panel", style)
		var label := _make_label(27)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
		label.add_theme_constant_override("outline_size", 2)
		label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.45))
		panel.add_child(label)
		column.add_child(panel)
		_prize_rows[amount] = [style, label]
	add_child(column)
	var preset := Control.PRESET_CENTER_RIGHT if right else Control.PRESET_CENTER_LEFT
	column.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, 24)
	column.grow_vertical = Control.GROW_DIRECTION_BOTH
	if right:
		column.grow_horizontal = Control.GROW_DIRECTION_BEGIN


func _make_label(size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	return label


func _make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(160, 60)
	button.add_theme_font_size_override("font_size", 28)
	return button
