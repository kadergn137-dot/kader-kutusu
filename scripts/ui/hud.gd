extends CanvasLayer
## Bilgi satırı ve soru penceresi. Metinler strings.csv'den gelir.

signal answered(yes: bool)
signal restart_pressed
signal language_pressed

var _message: Label
var _dialog: PanelContainer
var _dialog_text: Label
var _yes: Button
var _no: Button
var _language: Button


func _ready() -> void:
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
	add_child(_language)
	_language.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 12)
	_language.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_language.grow_vertical = Control.GROW_DIRECTION_BEGIN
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
